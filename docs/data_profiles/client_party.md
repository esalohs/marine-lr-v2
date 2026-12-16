# Profile: crb_we_di_uat.raw.client_party

* Rows: 48 | Size: 1978 bytes | Files: 1 | Figures: exact
* Grain: one row per client party | Primary key: party_id (verified by pattern C: 0 duplicates, 0 nulls) | Role: dimension
* Update cadence: static snapshot: 2 data commits (CREATE OR REPLACE TABLE, WRITE) between 2026-12-10 21:15:40 and 2026-12-10 21:15:41 UTC, none since (DESCRIBE HISTORY, maintenance ignored)
* Table type: MANAGED. Client parties; is_broker_office separates broker offices from insured clients.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| party_id | bigint | 0.0 | 48 | 1.0 | key |  |
| global_party_id | bigint | 0.0 | 47 | 0.9792 | dimension | not unique |
| party_name | string | 0.0 | 48 | 1.0 | text | sensitive (values withheld); avg length 28.1 |
| is_broker_office | boolean | 0.0 | 2 | 0.0417 | dimension |  |

## Value distributions

* `is_broker_office`: False (45), True (3)

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| party_id (referenced by; rate is unreferenced right keys) | crb_we_di_uat.published.loss_claims.client_party_id | 0.1042 | many_to_one |
| global_party_id (referenced by; rate is unreferenced right keys) | crb_we_di_uat.raw.eclipse_loss.GlobalClientId | 0.0851 | many_to_many (failed: do not use) |

## Coded values

No glossary `## Values from EDA` columns in this table; low-cardinality columns are listed under Value distributions.

## Lineage
upstream_tables: 0, downstream_tables: 9, last_seen: 2026-12-16 11:59:08 UTC (system.access.table_lineage, 90 days; counts only)

## Usage
queries_30d: 2, users_30d: 1 (system.query.history, word-boundary rlike).
Common join/filter columns: skipped (usage sample not diverse: 2 distinct query shapes)

## Data quality flags

* `global_party_id` is not unique (47 distinct over 48 rows): not a join key (join eclipse_loss_to_client_party failed).
* 3 parties are broker offices (`is_broker_office` true); filter them out of client dimensions.
* 5 parties have no claim.

## Materialization signals

none
