# Profile: crb_we_di_uat.published.claim_policy

* Rows: 219 | Size: n/a (materialized view: DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per PAS policy (policy register, including nil-claim policies) | Primary key: claim_policy_id (verified by pattern C: 0 duplicates, 0 nulls) | Role: bridge
* Update cadence: materialized view refreshed by the upstream pipeline; last refresh 2026-12-10 21:16:41 UTC (information_schema.tables.last_altered; DESCRIBE HISTORY not supported on materialized views)
* Table type: MATERIALIZED_VIEW. Policy register bridging loss_claims.claim_policy_id to pas_policy; materialized view.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| claim_policy_id | bigint | 0.0 | 219 | 1.0 | key |  |
| claim_policy_key | string | 0.0 | 219 | 1.0 | text | sensitive (values withheld); avg length 36.0 |
| pas_policy_id | bigint | 0.0 | 219 | 1.0 | fk | joins: claim_policy_to_pas_policy |
| policy_number | string | 0.0 | 219 | 1.0 | fk | joins: claim_policy_to_pas_policy_by_number |
| placement_id | string | 0.0 | 44 | 0.2009 | dimension |  |
| policy_effective_date | date | 0.0 | 6 | 0.0274 | date |  |
| policy_expiration_date | date | 0.0 | 6 | 0.0274 | date |  |
| etl_updated_date | timestamp | 0.0 | 1 | 0.0046 | date | single value |

## Value distributions

* `policy_effective_date`: 2025-01-01 (44), 2023-01-01 (44), 2024-01-01 (44), 2022-01-01 (43), 2021-01-01 (42), 2026-01-01 (2)
* `policy_expiration_date`: 2025-12-31 (44), 2023-12-31 (44), 2024-12-31 (44), 2022-12-31 (43), 2021-12-31 (42), 2026-12-31 (2)
* `etl_updated_date`: 2026-12-10 21:16:35.877763 (219)
* `policy_effective_date` range: min 2021-01-01, max 2026-01-01
* `policy_expiration_date` range: min 2021-12-31, max 2026-12-31
* `etl_updated_date` range: min 2026-12-10 21:16:35.877763, max 2026-12-10 21:16:35.877763

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| claim_policy_id (referenced by; rate is unreferenced right keys) | crb_we_di_uat.published.loss_claims.claim_policy_id | 0.0457 | many_to_one |
| pas_policy_id | crb_we_di_uat.raw.pas_policy.policy_id | 0.0 | one_to_one |
| policy_number | crb_we_di_uat.raw.pas_policy.policy_number | 0.0 | one_to_one |

## Coded values

No glossary `## Values from EDA` columns in this table; low-cardinality columns are listed under Value distributions.

## Lineage
upstream_tables: 1, downstream_tables: 2, last_seen: 2026-12-16 11:58:53 UTC (system.access.table_lineage, 90 days; counts only)

## Usage
queries_30d: 5, users_30d: 1 (system.query.history, word-boundary rlike).
Common join/filter columns: claim_policy_id

## Data quality flags

* 10 of 219 policies have no claim (nil-claim policies; 2 are 2026 policies with no claims yet).

## Materialization signals

* multi_join (loss ratio path, bridge)
