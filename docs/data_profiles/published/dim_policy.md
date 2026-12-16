# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.dim_policy

* Rows: 219 | Size: n/a (materialized view; DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per policy, including the 10 nil-claim policies | Primary key: policy_id (verified by pattern C, 0 duplicate keys; policy_number is also unique) | Role: dimension
* Update cadence: pipeline-managed materialized view, refresh schedule MANUAL (refreshed by the data pipeline run); last refresh 2026-12-16T14:58:27Z, type RECOMPUTED (DESCRIBE TABLE EXTENDED refresh information; DESCRIBE HISTORY is not supported on materialized views)
* Table comment: one row per policy, including nil-claim policies. gross_premium is the written premium (Gate 1 premium_basis); USD at the latest rate on or before the claim valuation date.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | bigint | 0.0 | 219 | 1.0 | key | primary key; referenced by both facts |
| policy_number | string | 0.0 | 219 | 1.0 | key | alternate key, length 8 |
| underwriting_year | int | 0.0 | 6 | 0.027 | dimension | 2021-2026 |
| inception_date | date | 0.0 | 6 | 0.027 | date | always 1 January of underwriting_year |
| expiration_date | date | 0.0 | 6 | 0.027 | date | always 31 December of underwriting_year |
| risk_covered | string | 0.0 | 1 | 0.005 | dimension | constant `CARGO INTERNATIONAL` |
| premium_currency_code | string | 0.0 | 1 | 0.005 | dimension | constant `USD` |
| gross_premium | decimal | 0.0 | 3 | 0.014 | measure | written premium, native currency (synthetic) |
| gross_premium_usd | decimal | 0.0 | 3 | 0.014 | measure | written premium in USD; equals gross_premium (all USD) |
| hereto_share_pct | decimal | 0.0 | 1 | 0.005 | measure | constant 100.0; not additive |

## Value distributions
* underwriting_year: 2021 42 (19.18%), 2022 43 (19.63%), 2023 44 (20.09%), 2024 44 (20.09%), 2025 44 (20.09%), 2026 2 (0.91%).
* inception_date / expiration_date: one value per underwriting year (yyyy-01-01 / yyyy-12-31), same counts as underwriting_year.
* gross_premium (= gross_premium_usd): 500,000 214 (97.72%), 1,000,000 4 (1.83%), 25,000,000 1 (0.46%); min 500,000, max 25,000,000, sum 136,000,000; no negatives.
* hereto_share_pct: 100.0 for all rows.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | referenced by fact_claim_financial.policy_id | 0.0 (fact side) | many_to_one (fact to dim); 10/219 policies unreferenced (0.0457) |
| policy_id | referenced by fact_policy_loss_ratio.policy_id | 0.0 | one_to_one; 0/219 unreferenced |

## Coded values
* premium_currency_code: USD 219. meaning: ISO 4217 currency code (glossary `reporting_currency_conversion`).
* risk_covered: CARGO INTERNATIONAL 219. meaning: not confirmed.

## Lineage
upstream_tables 3, downstream_tables 1, entity_types 1, last_seen 2026-12-16 (system.access.table_lineage, last 90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes). New table (created 2026-12-16).

## Data quality flags
* 2026 underwriting year has only 2 policies and no claims yet (immature year); exclude or flag it in loss ratio trends.
* premium_currency_code, risk_covered and hereto_share_pct are constant: low analytical value as dimensions.
* gross_premium is the written (synthetic fixture) premium, not the final adjusted premium (Gate 1 premium_basis decision).
* One policy carries 25,000,000 premium (18% of total premium): it is in underwriting year 2021 and dominates that year's premium (25.0M of 45.5M).

## Materialization signals
* hot_table (tie: all 4 published tables have queries_30d 2; ties at the cut-off are included). Not large; no other signal.
