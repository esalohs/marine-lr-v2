# Profile: crb_we_di_uat.published.loss_claims

* Rows: 223 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per claim (broker claim number) | Primary key: claim_id (verified by pattern C: 0 duplicates, 0 nulls) | Role: fact
* Update cadence: materialized view refreshed by the upstream pipeline; last refresh 2026-12-10 21:16:53 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY not supported on materialized views)
* Table type: MATERIALIZED_VIEW. Curated claim header: client, policy, risk location, accident and close dates; materialized view.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_id | bigint | 0.0 | 223 | 1.0 | key |  |
| claim_key | string | 0.0 | 223 | 1.0 | text | sensitive (values withheld); avg length 25.0 |
| lob_id | bigint | 0.0 | 1 | 0.0045 | dimension | single value |
| loss_id | bigint | 0.0 | 223 | 1.0 | dimension |  |
| claim_policy_id | bigint | 0.0 | 209 | 0.9372 | fk | joins: loss_claims_to_claim_policy |
| risk_location_id | bigint | 0.0 | 2 | 0.009 | dimension |  |
| client_party_id | bigint | 0.0 | 43 | 0.1928 | fk | joins: loss_claims_to_client_party |
| data_source_instance_id | int | 0.0 | 1 | 0.0045 | dimension | single value |
| claim_scope_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| carrier_claim_number | string | 0.0 | 223 | 1.0 | text | sensitive (values withheld); avg length 24.5 |
| broker_claim_number | string | 0.0 | 223 | 1.0 | dimension |  |
| claim_status_code | string | 0.0 | 2 | 0.009 | dimension |  |
| cause_of_loss_code | string | 0.0 | 1 | 0.0045 | dimension | single value |
| claimant_name | string | 1.0 | 0 | 0.0 | dimension | always null |
| coverage_type | string | 0.0 | 1 | 0.0045 | dimension | single value |
| description | string | 0.0 | 2 | 0.009 | text | sensitive (values withheld); avg length 32.0 |
| litigation_description | string | 1.0 | 0 | 0.0 | dimension | always null |
| error_details | string | 1.0 | 0 | 0.0 | dimension | always null |
| consistency_grade | string | 0.0 | 1 | 0.0045 | dimension | single value |
| is_inconsistent | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| is_litigation | boolean | 0.0 | 1 | 0.0045 | dimension | single value |
| accident_date | date | 0.0 | 5 | 0.0224 | date |  |
| close_date | date | 0.009 | 6 | 0.0269 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0045 | date | single value |

## Value distributions

* `lob_id`: 1 (223)
* `risk_location_id`: 4738093535550157336 (112), 4775395299495206714 (111)
* `data_source_instance_id`: 50000 (223)
* `claim_scope_code`: MARINE_CARGO (223)
* `coverage_type`: Marine Cargo (223)
* `consistency_grade`: High (223)
* `is_inconsistent`: False (223)
* `is_litigation`: False (223)
* `accident_date`: 2025-02-15 (46), 2024-02-15 (46), 2023-02-15 (45), 2021-02-15 (43), 2022-02-15 (43)
* `close_date`: 2023-05-15 (45), 2025-05-15 (45), 2024-05-15 (44), 2021-05-15 (43), 2022-05-15 (43), None (2), 2026-01-15 (1)
* `etl_updated_date`: 2026-12-10 21:16:42.718265 (223)
* `accident_date` range: min 2021-02-15, max 2025-02-15
* `close_date` range: min 2021-05-15, max 2026-01-15
* `etl_updated_date` range: min 2026-12-10 21:16:42.718265, max 2026-12-10 21:16:42.718265

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_policy_id | crb_we_di_uat.published.claim_policy.claim_policy_id | 0.0 | many_to_one |
| client_party_id | crb_we_di_uat.raw.client_party.party_id | 0.0 | many_to_one |
| claim_id (referenced by; rate is unreferenced right keys) | crb_we_di_uat.published.loss_claims_financial_detail.claim_id | 0.0 | many_to_one |
| broker_claim_number (referenced by; rate is unreferenced right keys) | crb_we_di_uat.raw.eclipse_loss.BrokerClaimNumber | 0.0 | many_to_one |

## Coded values

* `claim_status_code`: Closed (221), Open (2) — meaning: not confirmed
* `cause_of_loss_code`: CARGO_DAMAGE (223) — meaning: not confirmed

## Lineage
upstream_tables: 4, downstream_tables: 3, last_seen: 2026-12-16 11:58:55 UTC (system.access.table_lineage, 90 days; counts only)

## Usage
queries_30d: 7, users_30d: 1 (system.query.history, word-boundary rlike).
Common join/filter columns: claim_id, claim_policy_id

## Data quality flags

* `claimant_name`, `litigation_description`, `error_details` always null.
* `close_date` null on 2 rows (the 2 Open claims).
* `cause_of_loss_code` is a single value: no general average or particular average split in the published claim (open question 2).
* `description` (2 distinct, sensitive by name) is the only place general average text appears in this table (per docs/scope/proposed_scope.md; not re-read here).

## Materialization signals

* hot_table (queries_30d 7, tie at the cut-off)
* multi_join (loss ratio path)
* fan_out: read from financial detail, many_to_one (up to 4 rows per claim)
