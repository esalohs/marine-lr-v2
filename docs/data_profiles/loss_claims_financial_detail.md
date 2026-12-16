# Profile: crb_we_di_uat.published.loss_claims_financial_detail

* Rows: 447 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per claim participation financial position (claim x participation, native currency) | Primary key: loss_claims_financial_detail_id (verified by pattern C: 0 duplicates, 0 nulls) | Role: fact
* Update cadence: materialized view refreshed by the upstream pipeline; last refresh 2026-12-10 21:16:59 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY not supported on materialized views)
* Table type: MATERIALIZED_VIEW. Native-currency incurred, paid, outstanding and recovered amounts at valued_as_of; materialized view.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| loss_claims_financial_detail_id | bigint | 0.0 | 447 | 1.0 | key |  |
| loss_claims_financial_detail_key | string | 0.0 | 447 | 1.0 | text | sensitive (values withheld); avg length 33.5 |
| claim_id | bigint | 0.0 | 223 | 0.4989 | fk | joins: financial_detail_to_loss_claims |
| claim_movement_settlement_id | bigint | 0.0 | 447 | 1.0 | dimension |  |
| claim_party_role_relationship_id | bigint | 0.0 | 447 | 1.0 | dimension |  |
| currency_code | string | 0.0 | 3 | 0.0067 | fk | joins: financial_detail_to_fx_rates_asof |
| error_details | string | 0.0 | 1 | 0.0022 | dimension | single value |
| consistency_grade | string | 0.0 | 1 | 0.0022 | dimension | single value |
| incurred_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| incurred_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| incurred_expense | decimal(18,2) | 0.0 | 81 | 0.1812 | measure |  |
| incurred_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure |  |
| paid_claim | decimal(18,2) | 0.0 | 436 | 0.9754 | measure |  |
| paid_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| paid_expense | decimal(18,2) | 0.0 | 78 | 0.1745 | measure |  |
| paid_total | decimal(18,2) | 0.0 | 447 | 1.0 | measure |  |
| outstanding_claim | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| outstanding_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| outstanding_expense | decimal(18,2) | 0.0 | 3 | 0.0067 | measure |  |
| outstanding_total | decimal(18,2) | 0.0 | 5 | 0.0112 | measure |  |
| recovered_claim | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_medical | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_expense | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| recovered_total | decimal(18,2) | 0.0 | 1 | 0.0022 | measure | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| is_current | boolean | 0.0 | 1 | 0.0022 | dimension | single value |
| valued_as_of | date | 0.0 | 1 | 0.0022 | date | single value |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0022 | date | single value |

## Value distributions

* `error_details`:  (447)
* `consistency_grade`: High (447)
* `is_inconsistent`: False (447)
* `is_current`: True (447)
* `valued_as_of`: 2026-12-10 (447)
* `etl_updated_date`: 2026-12-10 21:16:57.374789 (447)
* `incurred_claim` range: min 0.00, max 12000000.00, avg 54916.57, sum 24547709.00
* `incurred_medical` range: min 0.00, max 0.00, avg 0.0, sum 0.00
* `incurred_expense` range: min 0.00, max 6000.00, avg 271.33, sum 121285.00
* `incurred_total` range: min 0.00, max 12006000.00, avg 55187.91, sum 24668994.00
* `paid_claim` range: min 0.00, max 12000000.00, avg 54764.45, sum 24479709.00
* `paid_medical` range: min 0.00, max 0.00, avg 0.0, sum 0.00
* `paid_expense` range: min 0.00, max 6000.00, avg 266.86, sum 119285.00
* `paid_total` range: min 0.00, max 12006000.00, avg 55031.31, sum 24598994.00
* `outstanding_claim` range: min 0.00, max 29400.00, avg 152.13, sum 68000.00
* `outstanding_medical` range: min 0.00, max 0.00, avg 0.0, sum 0.00
* `outstanding_expense` range: min 0.00, max 600.00, avg 4.47, sum 2000.00
* `outstanding_total` range: min 0.00, max 30000.00, avg 156.6, sum 70000.00
* `recovered_claim` range: min 0.00, max 0.00, avg 0.0, sum 0.00
* `recovered_medical` range: min 0.00, max 0.00, avg 0.0, sum 0.00
* `recovered_expense` range: min 0.00, max 0.00, avg 0.0, sum 0.00
* `recovered_total` range: min 0.00, max 0.00, avg 0.0, sum 0.00
* `valued_as_of` range: min 2026-12-10, max 2026-12-10
* `etl_updated_date` range: min 2026-12-10 21:16:57.374789, max 2026-12-10 21:16:57.374789

Amounts are summed across mixed currencies above (USD, GBP, EUR); use them for shape only, not as totals.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_id | crb_we_di_uat.published.loss_claims.claim_id | 0.0 | many_to_one |
| currency_code | crb_we_di_uat.raw.fx_rates.currency_code (as-of, rate_type = 'ECLIPSE') | 0.0 | many_to_one |

## Coded values

* `currency_code`: USD (167), GBP (154), EUR (126) — meaning: ISO 4217 currency codes

## Lineage
upstream_tables: 2, downstream_tables: 1, last_seen: 2026-12-16 11:58:27 UTC (system.access.table_lineage, 90 days; counts only)

## Usage
queries_30d: 5, users_30d: 1 (system.query.history, word-boundary rlike).
Common join/filter columns: claim_id, is_current

## Data quality flags

* All `recovered_*` columns are 0 on every row, and all `*_medical` columns are 0: net of recoveries equals gross in the published layer.
* `valued_as_of` single value 2026-12-10; `is_current` true on all rows (current-valuation snapshot, no history).
* Up to 4 rows per claim: sum to claim before joining to `loss_claims`.

## Materialization signals

* multi_join (loss ratio path)
* fan_out: up to 4 rows per claim; aggregate before joining claim to policy
