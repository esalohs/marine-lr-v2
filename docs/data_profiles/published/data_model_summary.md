# Data Model Summary — marine_cargo_loss_ratio (published tables)

Written by session 28 (wave d7, job run 247035117893071). Scope: the 4 published materialized views in `crb_we_marine_uat.dev_ethan_lee_published_v2` (the schema `sdk_config.json` lists in `source_schemas`), built by the data pipeline (session 25, update completed 2026-12-16 14:58 UTC). Not the original sources (see `../data_model_summary.md`, session 04) and not transform. The schema also holds 4 internal `__materialization_mat_*` backing tables of the pipeline; they are implementation detail and not profiled. All figures exact (largest table 224 rows). Read-only SQL on serverless.

## Tables
| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial | 224 | one row per claim and claim currency at the valuation date (223 claims) | claim_id, currency_code | fact | [fact_claim_financial](fact_claim_financial.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio | 219 | one row per policy (USD premium and claim totals), including 10 nil-claim policies | policy_id | fact | [fact_policy_loss_ratio](fact_policy_loss_ratio.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy | 219 | one row per policy, including nil-claim policies | policy_id | dimension | [dim_policy](dim_policy.md) |
| crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client | 48 | one row per local client party (3 are broker offices) | party_id | dimension | [dim_client](dim_client.md) |

## Entity-relationship diagram
```mermaid
erDiagram
  DIM_POLICY ||--o{ FACT_CLAIM_FINANCIAL : "policy_id = policy_id"
  DIM_CLIENT ||--o{ FACT_CLAIM_FINANCIAL : "party_id = client_party_id"
  DIM_POLICY ||--|| FACT_POLICY_LOSS_RATIO : "policy_id = policy_id"
  DIM_CLIENT |o--o{ FACT_POLICY_LOSS_RATIO : "party_id = client_party_id (null for nil-claim policies)"
  FACT_POLICY_LOSS_RATIO ||--o{ FACT_CLAIM_FINANCIAL : "policy_id = policy_id"
```

## Joins
| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial | crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial GROUP BY k0), r AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial | crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client | client_party_id = party_id | many_to_one | 0.0 | WITH l AS (SELECT `client_party_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial GROUP BY k0), r AS (SELECT `party_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio | crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy | policy_id = policy_id | one_to_one | 0.0 | WITH l AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio GROUP BY k0), r AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio | crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client | client_party_id = party_id | many_to_one | 0.0 | WITH l AS (SELECT `client_party_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio GROUP BY k0), r AS (SELECT `party_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial | crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio | policy_id = policy_id | many_to_one | 0.0 | WITH l AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial GROUP BY k0), r AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |

Orphan rate (pattern D) excludes null left keys; pattern D2 counts right keys never referenced. Pattern D: `SELECT count(*) AS left_rows, count_if(l.<lk> IS NOT NULL AND r.<rk> IS NULL) AS orphan_rows, count_if(l.<lk> IS NULL) AS null_key_rows FROM <left> l LEFT JOIN (SELECT DISTINCT <rk> FROM <right>) r ON l.<lk> = r.<rk>`. Pattern D2: `SELECT count(*) AS right_keys, count_if(l.<lk> IS NULL) AS unreferenced_keys FROM (SELECT DISTINCT <rk> FROM <right>) r LEFT JOIN (SELECT DISTINCT <lk> FROM <left>) l ON r.<rk> = l.<lk>`.

Join detail:

* `fact_claim_financial -> dim_policy`: max rows per key left 4 / right 1; matched keys 209; left rows 224, orphans 0, null keys 0; unreferenced right keys 10/219 (0.0457), the nil-claim policies. underwriting_year agrees on all 224 rows.
* `fact_claim_financial -> dim_client`: max rows per key left 17 / right 1; matched keys 43; orphans 0, null keys 0; unreferenced right keys 5/48 (0.1042), including the 3 broker offices (no claim row references a broker office).
* `fact_policy_loss_ratio -> dim_policy`: max 1 / 1; matched keys 219; orphans 0; unreferenced 0/219. gross_premium_usd and underwriting_year agree on all 219 rows. Safe for `rely.at_most_one_match`.
* `fact_policy_loss_ratio -> dim_client`: max 5 / 1; matched keys 43; orphans 0; null keys 10 (the nil-claim policies, 4.57% of rows, 5,000,000 premium); unreferenced 5/48 (0.1042). Use a LEFT join and an `Unassigned` label so nil-claim premium stays in totals.
* `fact_claim_financial -> fact_policy_loss_ratio`: max 4 / 1; matched keys 209; orphans 0; unreferenced 10/219 (0.0457). client_party_id agrees on all 224 rows (one client per policy). Fact-to-fact: never sum fact_policy_loss_ratio measures through this join.

Totals tie out across the facts: incurred_gross_usd 25,233,969.99 and paid_usd 25,158,569.99 in both; claim_count sum 223 = distinct claim_id in fact_claim_financial; premium 136,000,000 in both fact_policy_loss_ratio and dim_policy.

## Materialization candidates
| table_or_join | signals | suggested dimensions | note |
|---|---|---|---|
| fact_policy_loss_ratio | multi_join (already materialized), hot_table (tie) | underwriting_year, client (dim_client.party_id / party_name), is_broker_office | Policy-grain pre-aggregate: the loss ratio source. Ratio = sum(incurred) / sum(gross_premium_usd); never average per-policy ratios. |
| fact_claim_financial -> fact_policy_loss_ratio | fan_out | n/a | Premium repeats per claim row (up to 4); keep premium measures on the policy-grain table. |
| fact_claim_financial -> dim_policy / dim_client | multi_join, hot_table (tie) | underwriting_year, conveyance, is_general_average, claim_status_code, currency_code | Claim-level measures (incurred, paid, outstanding, GA split) by conveyance and currency. |

No table exceeds 10M rows (`large_table` not set). Usage is too thin to set `filter_columns` (1 query shape per table); `hot_table` is a 4-way tie at 2 queries in 30 days, so it carries no ranking information.

## Data quality flags
| table | column | issue | impact on metric views |
|---|---|---|---|
| fact_claim_financial | claim_id | not unique alone: 1 claim has two currency rows (224 rows, 223 claims) | claim count = `count(DISTINCT claim_id)` |
| fact_claim_financial | incurred_gross, paid, outstanding, recovered, incurred_net | native amounts in 3 currencies (USD 84, GBP 77, EUR 63 rows) | sum native amounts only grouped by currency_code; totals use `_usd` columns |
| fact_claim_financial, fact_policy_loss_ratio | recovered, recovered_usd, incurred_net(_usd) | recoveries 0 on every row; net = gross | gross and net loss ratio identical in this data; keep both measures (request) but expect equal values |
| fact_claim_financial | accident_year | equals underwriting_year on every row | do not present as an independent cut until the data differs |
| fact_claim_financial | conveyance | only 2 values; no premium at conveyance grain; 8 policies have claims on both conveyances | loss ratio by conveyance has no clean premium denominator: offer incurred by conveyance, or a ratio only with an agreed premium allocation (open design point) |
| fact_claim_financial | is_general_average | 1 GA claim (92,000 USD, Closed) | GA population is tiny; fact_policy_loss_ratio carries incurred_general_average_usd / incurred_excl_general_average_usd for the separate track |
| fact_claim_financial | incurred_gross_usd | one claim of 20,010,000 is about 79% of total USD incurred (UW year 2021) | 2021 loss ratio dominated by one claim |
| fact_policy_loss_ratio | client_party_id | null for 10 nil-claim policies | LEFT join to dim_client with `Unassigned` |
| dim_policy | underwriting_year | 2026 has 2 policies and no claims | flag immature year in trends |
| dim_policy | gross_premium | written (synthetic) premium, not final adjusted premium (Gate 1 premium_basis); one 2021 policy = 25.0M of 45.5M year premium | name the measure written premium |
| dim_policy | premium_currency_code, risk_covered, hereto_share_pct | constant (USD, CARGO INTERNATIONAL, 100) | low value as dimensions |
| dim_client | global_party_id | 47 values for 48 parties | group by party_id (control key) |
| dim_client | party_name | sensitive (values withheld) | may be used as a display dimension; no values in docs |
| fact_claim_financial | (rows) | 4 Eclipse claims held in transform quarantine are absent (session 25) | reconciliation (session 26) decides whether totals are complete |

## Not available
* `DESCRIBE DETAIL` and `DESCRIBE HISTORY`: not supported on materialized views (`EXPECT_TABLE_NOT_VIEW.NO_ALTERNATIVE`). Size and files are not reported; cadence comes from the refresh information in `DESCRIBE TABLE EXTENDED` (refresh schedule MANUAL, refreshed by the data pipeline).
* Declared constraints: none (`information_schema.table_constraints` returned 0 rows for the schema).
* Lineage and usage ran (system tables available); counts only.
