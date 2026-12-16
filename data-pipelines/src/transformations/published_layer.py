"""Published layer for marine_lr_v2 (docs/design/pipeline_design.md, section "Published tables").

Published tables are pipeline-owned materialized views created with fully qualified names in the
published schema (bundle variables ``catalog`` and ``published_schema``). They read the validated
transform tables, so they carry no expectations of their own; ratios are computed by the metric
views, not stored.

USD conversion (Gate 1 fx_rate_type = ECLIPSE, fx_conversion_date = valuation_date): native amount x
``rate_to_usd`` of the latest ``transform.fx_rate`` row on or before the valuation date.
"""

from pyspark import pipelines as dp
from pyspark.sql import DataFrame, Window
from pyspark.sql import functions as F

CATALOG = spark.conf.get("catalog")
PUBLISHED_SCHEMA = spark.conf.get("published_schema")


def pub(name: str) -> str:
    """Fully qualified published table name."""
    return f"{CATALOG}.{PUBLISHED_SCHEMA}.{name}"


def fx_as_of(df: DataFrame, keys: list, currency_col: str, date_col: str) -> DataFrame:
    """Add fx_rate_type, fx_rate_date and rate_to_usd: latest rate on or before date_col.

    ``keys`` must identify a row of ``df``.
    """
    fx = spark.read.table("fx_rate").select(
        F.col("currency_code").alias("_fx_currency"),
        F.col("rate_type").alias("fx_rate_type"),
        F.col("effective_date").alias("fx_rate_date"),
        "rate_to_usd",
    )
    joined = df.join(
        fx,
        (F.col(currency_col) == F.col("_fx_currency")) & (F.col("fx_rate_date") <= F.col(date_col)),
        "left",
    )
    latest = Window.partitionBy(*keys).orderBy(F.col("fx_rate_date").desc_nulls_last())
    return joined.withColumn("_fx_rk", F.row_number().over(latest)).where("_fx_rk = 1").drop("_fx_rk", "_fx_currency")


@dp.materialized_view(
    name=pub("dim_policy"),
    comment="One row per policy, including nil-claim policies. gross_premium is the written premium "
    "(Gate 1 premium_basis); USD at the latest rate on or before the claim valuation date.",
)
def dim_policy():
    policy = spark.read.table("policy")
    # The premium is converted at the build's claim valuation date (latest valued_as_of), so premium
    # and claims use the same rate; falls back to today if there is no claim valuation.
    as_of = spark.read.table("claim_financial").agg(
        F.coalesce(F.max("valued_as_of"), F.current_date()).alias("_premium_fx_date")
    )
    converted = fx_as_of(policy.crossJoin(as_of), ["policy_id"], "premium_currency_code", "_premium_fx_date")
    return converted.select(
        "policy_id",
        "policy_number",
        "underwriting_year",
        "inception_date",
        "expiration_date",
        "risk_covered",
        "premium_currency_code",
        "gross_premium",
        (F.col("gross_premium") * F.col("rate_to_usd")).alias("gross_premium_usd"),
        "hereto_share_pct",
    )


@dp.materialized_view(
    name=pub("dim_client"),
    comment="One row per local client party; party_id is the control's client_id. global_party_id is informational.",
)
def dim_client():
    return spark.read.table("client").select("party_id", "party_name", "is_broker_office", "global_party_id")


AMOUNTS = {  # published name -> transform.claim_financial column
    "incurred_gross": "incurred_total",
    "paid": "paid_total",
    "outstanding": "outstanding_total",
    "recovered": "recovered_total",
    "incurred_net": "incurred_net",
}


@dp.materialized_view(
    name=pub("fact_claim_financial"),
    comment="One row per claim and claim currency at the valuation date. Amounts in original currency "
    "and in USD (ECLIPSE rate on or before the valuation date). incurred_net = incurred_gross - recovered.",
)
def fact_claim_financial():
    financial = spark.read.table("claim_financial")
    claim = spark.read.table("claim").select(
        "claim_id", "broker_claim_number", "claim_policy_id", "client_party_id", "conveyance",
        "risk_location_id", "claim_status_code", "accident_year", "is_general_average",
    )
    policy = spark.read.table("policy").select("claim_policy_id", "policy_id", "underwriting_year")
    base = financial.join(claim, "claim_id").join(policy, "claim_policy_id")
    converted = fx_as_of(base, ["claim_id", "currency_code", "valued_as_of"], "currency_code", "valued_as_of")
    return converted.select(
        "claim_id",
        "broker_claim_number",
        "policy_id",
        "underwriting_year",
        "client_party_id",
        "conveyance",
        "risk_location_id",
        "claim_status_code",
        "accident_year",
        "is_general_average",
        "currency_code",
        "valued_as_of",
        "fx_rate_type",
        "fx_rate_date",
        *[F.col(src_col).alias(name) for name, src_col in AMOUNTS.items()],
        *[(F.col(src_col) * F.col("rate_to_usd")).alias(f"{name}_usd") for name, src_col in AMOUNTS.items()],
    )


@dp.materialized_view(
    name=pub("fact_policy_loss_ratio"),
    comment="One row per policy (USD): premium and claim totals for loss ratios. Nil-claim policies carry 0 "
    "claim amounts and a null client_party_id (shown as Unassigned). Ratios are computed by the metric views.",
)
def fact_policy_loss_ratio():
    policy = spark.read.table(pub("dim_policy")).select(
        "policy_id", "policy_number", "underwriting_year", "gross_premium_usd"
    )
    fact = spark.read.table(pub("fact_claim_financial"))
    ga = F.col("is_general_average")
    claims = fact.groupBy("policy_id").agg(
        # each policy with claims has exactly one client (design); max() picks it
        F.max("client_party_id").alias("client_party_id"),
        F.sum("incurred_gross_usd").alias("incurred_gross_usd"),
        F.sum("incurred_net_usd").alias("incurred_net_usd"),
        F.sum("paid_usd").alias("paid_usd"),
        F.sum("outstanding_usd").alias("outstanding_usd"),
        F.sum(F.when(ga, F.col("incurred_gross_usd")).otherwise(F.lit(0))).alias("incurred_general_average_usd"),
        F.sum(F.when(~ga, F.col("incurred_gross_usd")).otherwise(F.lit(0))).alias("incurred_excl_general_average_usd"),
        F.countDistinct("claim_id").alias("claim_count"),
    )
    measures = [
        "incurred_gross_usd", "incurred_net_usd", "paid_usd", "outstanding_usd",
        "incurred_general_average_usd", "incurred_excl_general_average_usd", "claim_count",
    ]
    joined = policy.join(claims, "policy_id", "left")
    return joined.select(
        "policy_id",
        "policy_number",
        "underwriting_year",
        # Gate 1 nil_claim_policy_client = unassigned: null here, labelled Unassigned downstream
        "client_party_id",
        "gross_premium_usd",
        *[F.coalesce(F.col(m), F.lit(0)).alias(m) for m in measures],
    )
