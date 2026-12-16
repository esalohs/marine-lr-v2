# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial

* Rows: 224 | Size: n/a (materialized view; DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per claim and claim currency at the valuation date | Primary key: claim_id, currency_code (verified by pattern C, 0 duplicates; broker_claim_number, currency_code is equivalent). claim_id alone is not unique: 223 claims, 1 claim has two currency rows (USD and EUR) | Role: fact
* Update cadence: pipeline-managed materialized view, refresh schedule MANUAL; last refresh 2026-12-16T14:58:27Z, type NO OPERATION (source unchanged) (DESCRIBE TABLE EXTENDED refresh information; DESCRIBE HISTORY is not supported on materialized views)
* Table comment: amounts in original currency and in USD (ECLIPSE rate on or before the valuation date). incurred_net = incurred_gross - recovered.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 0.996 | key | claim surrogate (part of the key) |
| broker_claim_number | string | 0.0 | 223 | 0.996 | key | long broker reference, length 16 |
| policy_id | bigint | 0.0 | 209 | 0.933 | fk | dim_policy.policy_id |
| underwriting_year | int | 0.0 | 5 | 0.022 | dimension | 2021-2025; equals dim_policy.underwriting_year on all rows |
| client_party_id | bigint | 0.0 | 43 | 0.192 | fk | dim_client.party_id; insured party, never a broker office |
| conveyance | string | 0.0 | 2 | 0.009 | dimension | vessel/voyage or storage location label |
| risk_location_id | bigint | 0.0 | 2 | 0.009 | key | location surrogate, 1:1 with conveyance |
| claim_status_code | string | 0.0 | 2 | 0.009 | dimension | latest Open/Closed |
| accident_year | int | 0.0 | 5 | 0.022 | dimension | 2021-2025; equals underwriting_year on every row |
| is_general_average | boolean | 0.0 | 2 | 0.009 | dimension | general average flag |
| currency_code | string | 0.0 | 3 | 0.013 | dimension | native currency (part of the key) |
| valued_as_of | date | 0.0 | 1 | 0.004 | date | 2026-12-10 |
| fx_rate_type | string | 0.0 | 1 | 0.004 | dimension | constant ECLIPSE |
| fx_rate_date | date | 0.0 | 1 | 0.004 | date | 2026-11-30 |
| incurred_gross | decimal | 0.0 | 224 | 1.0 | measure | native currency |
| paid | decimal | 0.0 | 224 | 1.0 | measure | native currency |
| outstanding | decimal | 0.0 | 3 | 0.013 | measure | native currency |
| recovered | decimal | 0.0 | 1 | 0.004 | measure | native currency; all 0 |
| incurred_net | decimal | 0.0 | 224 | 1.0 | measure | native currency; = incurred_gross - recovered |
| incurred_gross_usd | decimal | 0.0 | 224 | 1.0 | measure | USD |
| paid_usd | decimal | 0.0 | 224 | 1.0 | measure | USD |
| outstanding_usd | decimal | 0.0 | 3 | 0.013 | measure | USD |
| recovered_usd | decimal | 0.0 | 1 | 0.004 | measure | USD; all 0 |
| incurred_net_usd | decimal | 0.0 | 224 | 1.0 | measure | USD |

Native-currency measures must not be summed across currency_code (mixed USD, GBP, EUR); use the `_usd` columns for totals.

## Value distributions
* underwriting_year: 2021 44, 2022 43, 2023 45, 2024 46, 2025 46 (no 2026 claims).
* accident_year: same distribution as underwriting_year (equal on every row).
* conveyance: `Fictional Harbour Terminal` 113 (50.45%, storage location), `Canada to Finland` 111 (49.55%, voyage).
* claim_status_code: Closed 222 (99.11%), Open 2 (0.89%).
* is_general_average: false 223 (99.55%), true 1 (0.45%).
* currency_code: USD 84 (37.5%), GBP 77 (34.38%), EUR 63 (28.13%).
* valued_as_of 2026-12-10, fx_rate_date 2026-11-30, fx_rate_type ECLIPSE: one value each.
* incurred_gross / incurred_net: min 0, max 20,010,000, sum 24,668,994 (native, mixed currencies); 1 row with 0 incurred.
* incurred_gross_usd / incurred_net_usd: min 0, max 20,010,000, sum 25,233,969.99. paid_usd sum 25,158,569.99. outstanding_usd sum 75,400 (2 rows non-zero). recovered_usd 0 on all rows. No negative amounts.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | dim_policy.policy_id | 0.0 | many_to_one (max 4 rows per policy) |
| client_party_id | dim_client.party_id | 0.0 | many_to_one (max 17 rows per party) |
| policy_id | fact_policy_loss_ratio.policy_id | 0.0 | many_to_one (fact-to-fact; fan-out risk, see summary) |

## Coded values
* claim_status_code: Closed 222, Open 2. meaning: latest claim status (glossary `claim_status`).
* is_general_average: false 223, true 1 (Closed). meaning: general average claim, tracked as its own population (glossary `general_average`).
* currency_code: USD 84, GBP 77, EUR 63. meaning: ISO 4217 native currency (glossary `reporting_currency_conversion`).
* fx_rate_type: ECLIPSE 224. meaning: report-default rate type (column comment; glossary `reporting_currency_conversion`).
* conveyance: 2 labels (listed above). meaning: conveyance grouping (voyage or storage location), per column comment.

## Lineage
upstream_tables 4, downstream_tables 1, entity_types 1, last_seen 2026-12-16 (system.access.table_lineage, last 90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes). New table (created 2026-12-16).

## Data quality flags
* claim_id is not unique on its own (1 claim with two currency rows): count claims with `count(DISTINCT claim_id)`, not `count(*)` (223 vs 224).
* recovered and recovered_usd are 0 on every row, so gross and net incurred are identical in this data; net-of-recoveries measures will equal gross until recoveries arrive.
* accident_year equals underwriting_year on every row: the two dimensions are indistinguishable in this data.
* Only 2 conveyance values; one claim of 20,010,000 (USD) dominates incurred (about 79% of total USD incurred), concentrated in underwriting year 2021.
* Only 1 general average claim (92,000 USD incurred).
* 4 Eclipse claims are held in the transform quarantine and are not in this table (session 25 notes; reconciliation is session 26's).

## Materialization signals
* fan_out: joining to fact_policy_loss_ratio (policy grain) repeats premium per claim row; never sum premium through this table.
* multi_join: loss ratio by conveyance/client needs this table plus dim_policy (premium) and dim_client.
* hot_table (tie: all 4 published tables have queries_30d 2).
