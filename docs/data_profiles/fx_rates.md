# Profile: crb_we_di_uat.raw.fx_rates

* Rows: 30312 | Size: 26484 bytes | Files: 8 | Figures: exact
* Grain: one row per currency, rate type and effective date | Primary key: currency_code, rate_type, effective_date (verified by pattern C: 0 duplicates, 0 nulls) | Role: reference
* Update cadence: static snapshot: 2 data commits (CREATE OR REPLACE TABLE, WRITE) between 2026-12-10 21:15:35 and 2026-12-10 21:15:37 UTC, none since (DESCRIBE HISTORY, maintenance ignored)
* Table type: MANAGED. Daily FX rates to USD, four rate types.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| currency_code | string | 0.0 | 3 | 0.0001 | key |  |
| rate_type | string | 0.0 | 4 | 0.0001 | key |  |
| effective_date | date | 0.0 | 2526 | 0.0833 | key |  |
| rate_to_usd | decimal(19,8) | 0.0 | 9 | 0.0003 | measure |  |

## Value distributions

* `effective_date` range: min 2020-01-01, max 2026-11-30 (2526 dates per currency and rate type)
* `rate_to_usd` range: min 1.00000000, max 1.27254000, avg 1.12
* `rate_to_usd` by currency: USD 1.00000000 on all 10104 rows; GBP 1.26746000 to 1.27254000 (4 distinct); EUR 1.08782000 to 1.09218000 (4 distinct)

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| currency_code (referenced by; as-of on effective_date) | crb_we_di_uat.published.loss_claims_financial_detail.currency_code (as-of, rate_type = 'ECLIPSE') | n/a | many_to_one |
| currency_code (referenced by; as-of on effective_date) | crb_we_di_uat.raw.eclipse_loss.CurrencyCode (as-of, rate_type = 'ECLIPSE') | n/a | many_to_one |

## Coded values

* `rate_type`: ECLIPSE (7578), CLOSE (7578), CRRNT (7578), AVG (7578) — meaning: not confirmed
* `currency_code`: USD (10104), GBP (10104), EUR (10104) — meaning: ISO 4217 currency codes

## Lineage
upstream_tables: 0, downstream_tables: 1, last_seen: 2026-12-16 11:58:24 UTC (system.access.table_lineage, 90 days; counts only)

## Usage
queries_30d: 7, users_30d: 1 (system.query.history, word-boundary rlike).
Common join/filter columns: currency_code, effective_date, rate_type

## Data quality flags

* ECLIPSE rates end 2026-11-30, before the claim valuation date 2026-12-10: the as-of lookup uses the 2026-11-30 rate.
* `rate_to_usd` has 9 distinct values in total (synthetic data: GBP and EUR each vary within about 0.4%).
* USD has rate 1 on every row, for every rate type and date.

## Materialization signals

* hot_table (queries_30d 7, tie at the cut-off)
* multi_join: USD loss ratio adds the as-of FX lookup (5 tables)
* filter_columns: rate_type, currency_code
