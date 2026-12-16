# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.dim_client

* Rows: 48 | Size: n/a (materialized view; DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per local client party (including 3 broker offices) | Primary key: party_id (verified by pattern C, 0 duplicate keys) | Role: dimension
* Update cadence: pipeline-managed materialized view, refresh schedule MANUAL; last refresh 2026-12-16T14:58:13Z, type NO OPERATION (source unchanged) (DESCRIBE TABLE EXTENDED refresh information; DESCRIBE HISTORY is not supported on materialized views)
* Table comment: one row per local client party; party_id is the control's client_id. global_party_id is informational.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| party_id | bigint | 0.0 | 48 | 1.0 | key | primary key; matches the reconciliation control's client_id |
| party_name | string | 0.0 | 48 | 1.0 | dimension | sensitive (values withheld); avg length 28.1 |
| is_broker_office | boolean | 0.0 | 2 | 0.042 | dimension | true for broker offices, never the insured party |
| global_party_id | bigint | 0.0 | 47 | 0.979 | fk | groups approved name variants; informational |

## Value distributions
* is_broker_office: false 45 (93.75%), true 3 (6.25%).
* party_id: min 1, max 9003. global_party_id: min 1001, max 9003.
* party_name: values withheld (sensitive: `name` token, average length > 25).

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| party_id | referenced by fact_claim_financial.client_party_id | 0.0 (fact side) | many_to_one (fact to dim); 5/48 parties unreferenced (0.1042) |
| party_id | referenced by fact_policy_loss_ratio.client_party_id | 0.0 (10 null keys on the fact side) | many_to_one (fact to dim); 5/48 unreferenced (0.1042) |

## Coded values
* is_broker_office: false 45, true 3. meaning: true = broker office (column comment); no fact row references a broker office (0 of 224 claim financial rows).

## Lineage
upstream_tables 1, downstream_tables 0, entity_types 1, last_seen 2026-12-16 (system.access.table_lineage, last 90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes). New table (created 2026-12-16).

## Data quality flags
* global_party_id is not unique (47 values for 48 parties): one global client has two local parties. Group by party_id (the control key), not global_party_id, unless consolidating name variants is intended.
* 5 parties have no claim and no policy client assignment (includes the 3 broker offices); a count over dim_client differs from a count of clients through the facts.
* Filter `is_broker_office = false` when listing insured clients.

## Materialization signals
* hot_table (tie: all 4 published tables have queries_30d 2). Not large; no other signal.
