# Profile: crb_we_di_uat.raw.pas_policy

* Rows: 219 | Size: 4113 bytes | Files: 1 | Figures: exact
* Grain: one row per policy | Primary key: policy_id (verified by pattern C: 0 duplicates, 0 nulls) | Role: dimension
* Update cadence: static snapshot: 2 data commits (CREATE OR REPLACE TABLE, WRITE) between 2026-12-10 21:15:29 and 2026-12-10 21:15:32 UTC, none since (DESCRIBE HISTORY, maintenance ignored)
* Table type: MANAGED. PAS policy with gross_premium, currency and hereto share; loss ratio denominator.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | int | 0.0 | 219 | 1.0 | key |  |
| policy_number | string | 0.0 | 219 | 1.0 | dimension | alternate key |
| inception | date | 0.0 | 6 | 0.0274 | date |  |
| expiration | date | 0.0 | 6 | 0.0274 | date |  |
| insured_name | string | 0.0 | 44 | 0.2009 | text | sensitive (values withheld); avg length 28.9 |
| client_name | string | 0.0 | 4 | 0.0183 | dimension | name column, values withheld (conservative); avg length 17.9 |
| risk_covered | string | 0.0 | 1 | 0.0046 | dimension | single value |
| hereto_share_pct | decimal(9,4) | 0.0 | 1 | 0.0046 | measure | single value |
| gross_premium | decimal(19,4) | 0.0 | 3 | 0.0137 | measure |  |
| currency_code | string | 0.0 | 1 | 0.0046 | dimension | single value |

## Value distributions

* `inception`: 2025-01-01 (44), 2023-01-01 (44), 2024-01-01 (44), 2022-01-01 (43), 2021-01-01 (42), 2026-01-01 (2)
* `expiration`: 2025-12-31 (44), 2023-12-31 (44), 2024-12-31 (44), 2022-12-31 (43), 2021-12-31 (42), 2026-12-31 (2)
* `risk_covered`: CARGO INTERNATIONAL (219)
* `currency_code`: USD (219)
* `inception` range: min 2021-01-01, max 2026-01-01
* `expiration` range: min 2021-12-31, max 2026-12-31
* `hereto_share_pct` range: min 100.0000, max 100.0000, avg 100.0, sum 21900.00
* `gross_premium` range: min 500000.0000, max 25000000.0000, avg 621004.57, sum 136000000.00

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id (referenced by; rate is unreferenced right keys) | crb_we_di_uat.published.claim_policy.pas_policy_id | 0.0 | one_to_one |
| policy_number (referenced by; rate is unreferenced right keys) | crb_we_di_uat.published.claim_policy.policy_number | 0.0 | one_to_one |
| policy_id (referenced by; rate is unreferenced right keys) | crb_we_di_uat.raw.eclipse_loss.PASPolicyId | 0.0457 | many_to_one |
| policy_number (referenced by; rate is unreferenced right keys) | crb_we_di_uat.raw.eclipse_loss.PolicyNumber | 0.0457 | many_to_one |

## Coded values

No glossary `## Values from EDA` columns in this table; low-cardinality columns are listed under Value distributions.

## Lineage
upstream_tables: 0, downstream_tables: 13, last_seen: 2026-12-16 11:58:25 UTC (system.access.table_lineage, 90 days; counts only)

## Usage
queries_30d: 11, users_30d: 1 (system.query.history, word-boundary rlike).
Common join/filter columns: client_name, currency_code, hereto_share_pct, insured_name, policy_number, risk_covered

## Data quality flags

* `currency_code` is USD on all 219 rows: no original-currency premium (open question 3).
* `gross_premium` has only 3 distinct values (synthetic data).
* `hereto_share_pct` is 100 on every row.
* `insured_name` and `client_name` are names, withheld; client is carried by `loss_claims.client_party_id`, not by pas_policy.

## Materialization signals

* hot_table (queries_30d 11, top ceil(7/4)=2 with ties)
* multi_join: loss ratio needs claims (loss_claims_financial_detail -> loss_claims -> claim_policy) and premium (pas_policy): 4 tables
* filter_columns: currency_code, risk_covered, hereto_share_pct (categorical)
