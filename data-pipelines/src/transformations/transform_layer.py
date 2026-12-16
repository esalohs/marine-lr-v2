"""Transform layer for marine_lr_v2 (docs/design/pipeline_design.md, section "Transform tables").

Every transform table is built in three steps:

1. ``<table>_prepared`` (temporary view): cleaned columns plus ``_``-prefixed check columns that the
   expectations need (lookups such as "claim exists in transform.policy" cannot be written as
   subqueries inside an expectation, so they are joined in here).
2. ``<table>_validated`` (temporary view): the prepared rows with the design's expectations
   (fail / drop / warn), so the pipeline records their metrics.
3. ``<table>`` (materialized view, default transform schema): the validated rows with the designed
   columns only.

``<table>_quarantine`` (materialized view, transform schema) holds the rows a ``drop`` rule rejects:
one row per rejected row and failed rule, with ``_dq_rule`` and ``_dq_loaded_at``. A NULL rule result
counts as a failure in the quarantine, the same as a dropped row.
"""

from functools import reduce

from pyspark import pipelines as dp
from pyspark.sql import DataFrame, Window
from pyspark.sql import functions as F

SOURCE_CATALOG = spark.conf.get("source_catalog")
FX_RATE_TYPE = spark.conf.get("fx_rate_type")

GENERAL_AVERAGE_PATTERN = "general average"


def src(name: str) -> str:
    """Fully qualified source table name, e.g. src('raw.pas_policy')."""
    return f"{SOURCE_CATALOG}.{name}"


def _quarantine(prepared: DataFrame, columns: list, drop_rules: dict) -> DataFrame:
    """Rows rejected by any drop rule, one row per (row, failed rule)."""
    parts = [
        prepared.where(f"NOT coalesce(({condition}), false)")
        .select(*columns, F.lit(rule).alias("_dq_rule"))
        for rule, condition in drop_rules.items()
    ]
    if not parts:  # no drop rule: keep the table for shape, always empty
        parts = [prepared.where("false").select(*columns, F.lit(None).cast("string").alias("_dq_rule"))]
    return reduce(DataFrame.unionByName, parts).withColumn("_dq_loaded_at", F.current_timestamp())


def register_table(name, comment, prepared_fn, columns, fail=None, drop=None, warn=None):
    """Define <name>_prepared, <name>_validated, <name> and <name>_quarantine."""
    fail, drop, warn = fail or {}, drop or {}, warn or {}

    dp.temporary_view(name=f"{name}_prepared", comment=f"{name}: cleaned rows with check columns")(prepared_fn)

    def validated():
        return spark.read.table(f"{name}_prepared")

    if warn:
        validated = dp.expect_all(warn)(validated)
    if drop:
        validated = dp.expect_all_or_drop(drop)(validated)
    if fail:
        validated = dp.expect_all_or_fail(fail)(validated)
    dp.temporary_view(name=f"{name}_validated", comment=f"{name}: rows after expectations")(validated)

    def table():
        return spark.read.table(f"{name}_validated").select(*columns)

    dp.materialized_view(name=name, comment=comment)(table)

    def quarantine():
        return _quarantine(spark.read.table(f"{name}_prepared"), columns, drop)

    dp.materialized_view(
        name=f"{name}_quarantine",
        comment=f"Rows of {name} rejected by a drop expectation, with the rule name (_dq_rule).",
    )(quarantine)


def _top_label(df: DataFrame, key: str, label: str, out: str) -> DataFrame:
    """Most frequent non-null label per key (ties: alphabetical)."""
    counts = df.where(F.col(label).isNotNull()).groupBy(key, label).agg(F.count(F.lit(1)).alias("_n"))
    w = Window.partitionBy(key).orderBy(F.desc("_n"), F.asc(label))
    return (
        counts.withColumn("_rk", F.row_number().over(w))
        .where("_rk = 1")
        .select(key, F.col(label).alias(out))
    )


# ---------------------------------------------------------------------------
# transform.policy: one row per policy (pas_policy 1:1 claim_policy)
# ---------------------------------------------------------------------------

def policy_prepared():
    p = spark.read.table(src("raw.pas_policy")).alias("p")
    cp = spark.read.table(src("published.claim_policy")).alias("cp")
    return p.join(cp, F.col("cp.pas_policy_id") == F.col("p.policy_id"), "left").select(
        F.col("p.policy_id").cast("bigint").alias("policy_id"),
        F.col("cp.claim_policy_id").alias("claim_policy_id"),
        F.trim(F.col("p.policy_number")).alias("policy_number"),
        F.col("p.inception").cast("date").alias("inception_date"),
        F.col("p.expiration").cast("date").alias("expiration_date"),
        # Gate 1 underwriting_year_rule = year_of_policy_inception
        F.year(F.col("p.inception")).alias("underwriting_year"),
        # Gate 1 premium_basis = gross_premium_as_written_premium
        F.col("p.gross_premium").alias("gross_premium"),
        F.col("p.currency_code").alias("premium_currency_code"),
        F.col("p.hereto_share_pct").alias("hereto_share_pct"),
        F.col("p.risk_covered").alias("risk_covered"),
        F.col("cp.policy_effective_date").alias("_register_policy_effective_date"),
    )


register_table(
    "policy",
    "One row per policy: PAS policy joined 1:1 to the claim policy register. Underwriting year = year of inception.",
    policy_prepared,
    [
        "policy_id", "claim_policy_id", "policy_number", "inception_date", "expiration_date",
        "underwriting_year", "gross_premium", "premium_currency_code", "hereto_share_pct", "risk_covered",
    ],
    fail={"policy_id_not_null": "policy_id IS NOT NULL"},
    drop={
        "policy_in_register": "claim_policy_id IS NOT NULL",
        "premium_non_negative": "gross_premium >= 0",
        "premium_currency_present": "premium_currency_code IS NOT NULL",
        "dates_ordered": "inception_date <= expiration_date",
    },
    warn={"uw_year_matches_register": "year(_register_policy_effective_date) = underwriting_year"},
)


# ---------------------------------------------------------------------------
# transform.client: one row per local client party
# ---------------------------------------------------------------------------

def client_prepared():
    return spark.read.table(src("raw.client_party")).select(
        "party_id",
        F.trim("party_name").alias("party_name"),
        # informational only, never a join key (Gate 1 failed_join_eclipse_loss_to_client_party = accept)
        "global_party_id",
        "is_broker_office",
    )


register_table(
    "client",
    "One row per local client party. global_party_id is informational only and never a join key.",
    client_prepared,
    ["party_id", "party_name", "global_party_id", "is_broker_office"],
    fail={"party_id_not_null": "party_id IS NOT NULL"},
    warn={"party_name_present": "party_name IS NOT NULL AND trim(party_name) <> ''"},
)


# ---------------------------------------------------------------------------
# transform.eclipse_claim_attributes: one row per broker claim number
# ---------------------------------------------------------------------------

def eclipse_claim_attributes_prepared():
    e = spark.read.table(src("raw.eclipse_loss"))
    attrs = e.groupBy("BrokerClaimNumber").agg(
        F.bool_or(
            F.coalesce(F.lower(F.col("ClaimDescription")).contains(GENERAL_AVERAGE_PATTERN), F.lit(False))
        ).alias("has_general_average_text"),
        F.count(F.lit(1)).alias("movement_rows"),
        F.countDistinct("LocationName").alias("_location_labels"),
    )
    label = _top_label(e, "BrokerClaimNumber", "LocationName", "loss_location_label")
    published = (
        spark.read.table(src("published.loss_claims"))
        .where("broker_claim_number IS NOT NULL")
        .select(F.col("broker_claim_number").alias("BrokerClaimNumber"))
        .distinct()
        .withColumn("_in_published", F.lit(True))
    )
    return (
        attrs.join(label, "BrokerClaimNumber", "left")
        .join(published, "BrokerClaimNumber", "left")
        .select(
            F.col("BrokerClaimNumber").alias("broker_claim_number"),
            "loss_location_label",
            "has_general_average_text",
            "movement_rows",
            "_location_labels",
            F.coalesce(F.col("_in_published"), F.lit(False)).alias("_in_published_model"),
        )
    )


register_table(
    "eclipse_claim_attributes",
    "Eclipse attributes the published claim model drops (loss location label, general average text), "
    "one row per broker claim number. Claims not in the published model are quarantined.",
    eclipse_claim_attributes_prepared,
    ["broker_claim_number", "loss_location_label", "has_general_average_text", "movement_rows"],
    # Gate 1 eclipse_unmatched_claims = accept: the 4 unmatched claim numbers go to quarantine
    drop={"claim_in_published_model": "_in_published_model"},
    warn={"one_location_per_claim": "_location_labels = 1"},
)


# ---------------------------------------------------------------------------
# transform.claim: one row per published claim
# ---------------------------------------------------------------------------

def claim_prepared():
    lc = spark.read.table(src("published.loss_claims"))
    ea = spark.read.table("eclipse_claim_attributes")
    with_attrs = lc.join(ea, "broker_claim_number", "left")
    # Gate 1 conveyance_source = risk_location_label: one label per risk_location_id, taken from the
    # Eclipse location of the claims on that risk location (most frequent label).
    conveyance = _top_label(with_attrs, "risk_location_id", "loss_location_label", "conveyance")
    policies = spark.read.table("policy").select("claim_policy_id", F.lit(True).alias("_policy_exists"))
    clients = spark.read.table("client").select(
        F.col("party_id").alias("client_party_id"),
        F.lit(True).alias("_client_exists"),
        F.col("is_broker_office").alias("_client_is_broker_office"),
    )
    return (
        with_attrs.join(conveyance, "risk_location_id", "left")
        .join(policies, "claim_policy_id", "left")
        .join(clients, "client_party_id", "left")
        .select(
            "claim_id",
            "broker_claim_number",
            "claim_policy_id",
            "client_party_id",
            "risk_location_id",
            "conveyance",
            "claim_status_code",
            "accident_date",
            F.year("accident_date").alias("accident_year"),
            "close_date",
            # Gate 1 general_average_rule = description_text_published_or_eclipse
            (
                F.coalesce(F.lower(F.col("description")).contains(GENERAL_AVERAGE_PATTERN), F.lit(False))
                | F.coalesce(F.col("has_general_average_text"), F.lit(False))
            ).alias("is_general_average"),
            F.coalesce(F.col("_policy_exists"), F.lit(False)).alias("_policy_exists"),
            F.coalesce(F.col("_client_exists"), F.lit(False)).alias("_client_exists"),
            "_client_is_broker_office",
        )
    )


register_table(
    "claim",
    "One row per published claim, with conveyance (risk location label) and the general average flag.",
    claim_prepared,
    [
        "claim_id", "broker_claim_number", "claim_policy_id", "client_party_id", "risk_location_id",
        "conveyance", "claim_status_code", "accident_date", "accident_year", "close_date", "is_general_average",
    ],
    fail={"claim_id_not_null": "claim_id IS NOT NULL"},
    drop={
        "claim_has_policy": "_policy_exists",
        "claim_has_client": "_client_exists",
    },
    warn={
        "client_not_broker_office": "NOT coalesce(_client_is_broker_office, false)",
        "close_date_matches_status": "(claim_status_code = 'Open') = (close_date IS NULL)",
    },
)


# ---------------------------------------------------------------------------
# transform.fx_rate: one row per currency and effective date, chosen rate type
# ---------------------------------------------------------------------------

def fx_rate_prepared():
    # Gate 1 fx_rate_type = ECLIPSE (bundle variable fx_rate_type)
    fx = spark.read.table(src("raw.fx_rates")).where(F.col("rate_type") == F.lit(FX_RATE_TYPE))
    key = Window.partitionBy("currency_code", "rate_type", "effective_date")
    return fx.select(
        "currency_code",
        "rate_type",
        "effective_date",
        "rate_to_usd",
        F.count(F.lit(1)).over(key).alias("_key_rows"),
    )


register_table(
    "fx_rate",
    "FX rates to USD for the chosen rate type, one row per currency and effective date.",
    fx_rate_prepared,
    ["currency_code", "rate_type", "effective_date", "rate_to_usd"],
    fail={"key_unique": "_key_rows = 1"},
    drop={"rate_positive": "rate_to_usd > 0"},
    warn={"usd_is_one": "currency_code <> 'USD' OR rate_to_usd = 1"},
)


# ---------------------------------------------------------------------------
# transform.claim_financial: one row per claim, currency and valuation date (current valuation)
# ---------------------------------------------------------------------------

FINANCIAL_MEASURES = [
    "incurred_total", "paid_total", "outstanding_total", "recovered_total",
    "incurred_claim", "incurred_expense", "paid_claim", "paid_expense",
    "outstanding_claim", "outstanding_expense", "recovered_claim", "recovered_expense",
]
TOTALS = ["incurred_total", "paid_total", "outstanding_total", "recovered_total"]


def claim_financial_prepared():
    detail = spark.read.table(src("published.loss_claims_financial_detail")).where("is_current")
    any_total_null = reduce(lambda a, b: a | b, [F.col(c).isNull() for c in TOTALS])
    agg = detail.groupBy("claim_id", "currency_code", "valued_as_of").agg(
        *[F.sum(m).alias(m) for m in FINANCIAL_MEASURES],
        F.sum(F.when(any_total_null, 1).otherwise(0)).alias("_detail_rows_with_null_total"),
    )
    claims = spark.read.table("claim").select("claim_id", F.lit(True).alias("_claim_exists"))
    fx_first = spark.read.table("fx_rate").groupBy("currency_code").agg(
        F.min("effective_date").alias("_fx_first_date")
    )
    return (
        agg.join(claims, "claim_id", "left")
        .join(fx_first, "currency_code", "left")
        .select(
            "claim_id",
            "currency_code",
            "valued_as_of",
            *FINANCIAL_MEASURES,
            # Gate 1 recoveries_basis = booked_recoveries_published_recovered_total
            (F.col("incurred_total") - F.col("recovered_total")).alias("incurred_net"),
            "_detail_rows_with_null_total",
            F.coalesce(F.col("_claim_exists"), F.lit(False)).alias("_claim_exists"),
            F.coalesce(F.col("_fx_first_date") <= F.col("valued_as_of"), F.lit(False)).alias("_fx_available"),
        )
    )


register_table(
    "claim_financial",
    "Current-valuation claim amounts in native currency, summed to one row per claim, currency and "
    "valuation date. incurred_net = incurred_total - recovered_total.",
    claim_financial_prepared,
    ["claim_id", "currency_code", "valued_as_of", *FINANCIAL_MEASURES, "incurred_net"],
    drop={
        "amounts_not_null": " AND ".join(f"{c} IS NOT NULL" for c in TOTALS) + " AND _detail_rows_with_null_total = 0",
        "incurred_equals_paid_plus_outstanding": "abs(incurred_total - (paid_total + outstanding_total)) <= 0.01",
        "claim_exists": "_claim_exists",
        "currency_has_fx": "_fx_available",
    },
    warn={
        "incurred_equals_components": "abs(incurred_total - (incurred_claim + incurred_expense)) <= 0.01",
        "non_negative_amounts": " AND ".join(f"{c} >= 0" for c in TOTALS),
    },
)
