# Profile: crb_we_di_uat.raw.eclipse_loss

* Rows: 4553 | Size: 154517 bytes | Files: 1 | Figures: exact
* Grain: one row per claim movement per participation (Eclipse loss record) | Primary key: LossId (verified by pattern C: 0 duplicates, 0 nulls) | Role: fact
* Update cadence: static snapshot: 2 data commits (CREATE OR REPLACE TABLE, WRITE) between 2026-12-10 21:15:16 and 2026-12-10 21:15:24 UTC, none since (DESCRIBE HISTORY, maintenance ignored)
* Table type: MANAGED. Movement-level Eclipse loss records; source of the published claim tables, with recovery split and location text. Partitioned by `DataSourceInstanceId`.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| LossId | string | 0.0 | 4553 | 1.0 | key | sensitive (values withheld); avg length 36.0 |
| LossKey | string | 0.0 | 4553 | 1.0 | text | sensitive (values withheld); avg length 64.9 |
| DataSourceInstanceId | int | 0.0 | 1 | 0.0002 | dimension | single value |
| GlobalClientId | int | 0.0 | 43 | 0.0094 | fk | joins: eclipse_loss_to_client_party |
| PolicyNumber | string | 0.0 | 209 | 0.0459 | fk | joins: eclipse_loss_to_pas_policy_by_number |
| PolicyInception | date | 0.0 | 5 | 0.0011 | date |  |
| PolicyExpiration | date | 0.0 | 5 | 0.0011 | date |  |
| CarrierClaimNumber | string | 0.0 | 447 | 0.0982 | dimension |  |
| BrokerClaimNumber | string | 0.0 | 227 | 0.0499 | fk | joins: eclipse_loss_to_loss_claims |
| ClaimDescription | string | 0.0 | 2 | 0.0004 | text | sensitive (values withheld); avg length 32.0 |
| ClaimStatus | string | 0.0 | 2 | 0.0004 | dimension |  |
| ClassOfBusiness | string | 0.0 | 1 | 0.0002 | dimension | single value |
| ClaimType | string | 0.0 | 1 | 0.0002 | dimension | single value |
| CleansedClientName | string | 0.0 | 45 | 0.0099 | dimension | name column, values withheld (conservative); avg length 23.0 |
| ClientName | string | 0.0 | 45 | 0.0099 | dimension | name column, values withheld (conservative); avg length 23.0 |
| IncidentDate | date | 0.0 | 5 | 0.0011 | date |  |
| IncidentEndDate | date | 1.0 | 0 | 0.0 | date | always null |
| DateClaimOpened | date | 0.0 | 5 | 0.0011 | date |  |
| ClaimsReported | timestamp | 0.0 | 5 | 0.0011 | date |  |
| LocationName | string | 0.0 | 2 | 0.0004 | dimension | reference label (2 values); only conveyance proxy |
| DetailedLossLocation | string | 0.0 | 2 | 0.0004 | dimension | reference label (2 values) |
| CATStartdate | date | 1.0 | 0 | 0.0 | date | always null |
| CATEnddate | date | 1.0 | 0 | 0.0 | date | always null |
| lloydscatastrophecode | string | 1.0 | 0 | 0.0 | dimension | always null |
| ParticipationName | string | 0.0 | 2 | 0.0004 | text | sensitive (values withheld); avg length 39.5 |
| ParticipationDescription | string | 0.0 | 1 | 0.0002 | text | sensitive (values withheld); avg length 30.0; single value |
| ParticipationType | string | 0.0 | 3 | 0.0007 | dimension |  |
| PaidIndemnity | decimal(19,4) | 0.0 | 877 | 0.1926 | measure |  |
| OutstandingClaim | decimal(19,4) | 0.0 | 5 | 0.0011 | measure |  |
| TotalIncurred | decimal(19,4) | 0.0 | 1914 | 0.4204 | measure |  |
| PaidFees | decimal(19,4) | 0.0 | 295 | 0.0648 | measure |  |
| OutStandingFees | decimal(19,4) | 0.0 | 4 | 0.0009 | measure |  |
| RecoverySalvage | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoverySubrogation | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoveryIndemnity | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RecoveryEstimated | decimal(19,4) | 0.0 | 1 | 0.0002 | measure | single value |
| RiskCode | string | 0.0 | 1 | 0.0002 | dimension | single value |
| CurrencyCode | string | 0.0 | 3 | 0.0007 | fk | joins: eclipse_loss_to_fx_rates_asof |
| ActualSettlementDate | date | 0.0145 | 21 | 0.0046 | date |  |
| MovementDate | date | 0.0 | 21 | 0.0046 | date |  |
| IsActive | boolean | 0.0 | 2 | 0.0004 | dimension |  |
| PASPolicyId | int | 0.0 | 209 | 0.0459 | fk | joins: eclipse_loss_to_pas_policy |
| PASPolicySectionId | int | 0.0 | 209 | 0.0459 | dimension |  |
| LastUpdatedDate | timestamp | 0.0 | 21 | 0.0046 | date |  |
| ConsistencyGrade | string | 0.0 | 1 | 0.0002 | dimension | single value |
| Error_Details | string | 1.0 | 0 | 0.0 | dimension | always null |
| IsInconsistent | int | 0.0 | 1 | 0.0002 | dimension | single value |

## Value distributions

* `DataSourceInstanceId`: 50000 (4553)
* `PolicyInception`: 2024-01-01 (953), 2023-01-01 (934), 2025-01-01 (926), 2021-01-01 (880), 2022-01-01 (860)
* `PolicyExpiration`: 2024-12-31 (953), 2023-12-31 (934), 2025-12-31 (926), 2021-12-31 (880), 2022-12-31 (860)
* `ClassOfBusiness`: Marine Cargo (4553)
* `IncidentDate`: 2024-02-15 (953), 2023-02-15 (934), 2025-02-15 (926), 2021-02-15 (880), 2022-02-15 (860)
* `DateClaimOpened`: 2024-02-20 (953), 2023-02-20 (934), 2025-02-20 (926), 2021-02-20 (880), 2022-02-20 (860)
* `ClaimsReported`: 2024-02-20 10:00:00 (953), 2023-02-20 10:00:00 (934), 2025-02-20 10:00:00 (926), 2021-02-20 10:00:00 (880), 2022-02-20 10:00:00 (860)
* `LocationName`: Canada to Finland (2282), Fictional Harbour Terminal (2271)
* `DetailedLossLocation`: Canada to Finland (2282), Fictional Harbour Terminal (2271)
* `RiskCode`: V (4553)
* `IsActive`: False (4088), True (465)
* `ConsistencyGrade`: High (4553)
* `IsInconsistent`: 0 (4553)
* `PolicyInception` range: min 2021-01-01, max 2025-01-01
* `IncidentDate` range: min 2021-02-15, max 2025-02-15
* `DateClaimOpened` range: min 2021-02-20, max 2025-02-20
* `PaidIndemnity` range: min -12000000.0000, max 12000000.0000, avg 4.0, sum 18200.00
* `OutstandingClaim` range: min 0.0000, max 29400.0000, avg 19.11, sum 87000.00
* `TotalIncurred` range: min -12006000.0000, max 12006000.0000, avg 45.44, sum 206888.00
* `PaidFees` range: min -6000.0000, max 6000.0000, avg 10.61, sum 48294.00
* `OutStandingFees` range: min 0.0000, max 600.0000, avg 11.73, sum 53394.00
* `Recovery*` (all four): min 0.0000, max 0.0000
* `ActualSettlementDate` / `MovementDate` range: min 2021-03-01, max 2026-01-15
* `LastUpdatedDate` range: min 2021-03-01 12:00:00, max 2026-01-15 12:00:00

Amounts are summed across mixed currencies (USD, GBP, EUR); use them for shape only, not as totals.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| BrokerClaimNumber | crb_we_di_uat.published.loss_claims.broker_claim_number | 0.018 | many_to_one |
| PASPolicyId | crb_we_di_uat.raw.pas_policy.policy_id | 0.0 | many_to_one |
| PolicyNumber | crb_we_di_uat.raw.pas_policy.policy_number | 0.0 | many_to_one |
| GlobalClientId | crb_we_di_uat.raw.client_party.global_party_id | 0.0 | many_to_many (failed: do not use) |
| CurrencyCode | crb_we_di_uat.raw.fx_rates.currency_code (as-of, rate_type = 'ECLIPSE') | 0.0 | many_to_one |

## Coded values

* `ClaimStatus`: Closed (4487), Open (66) — meaning: not confirmed
* `ClaimType`: Cargo (4553) — meaning: not confirmed
* `ParticipationType`: UW (2280), Consortium (1141), Pool (1132) — meaning: not confirmed
* `CurrencyCode`: USD (1689), GBP (1564), EUR (1300) — meaning: ISO 4217 currency codes

## Lineage
upstream_tables: 0, downstream_tables: 1, last_seen: 2026-12-16 11:59:08 UTC (system.access.table_lineage, 90 days; counts only)

## Usage
queries_30d: 1, users_30d: 1 (system.query.history, word-boundary rlike).
Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes)

## Data quality flags

* 82 rows (4 broker claim numbers: 227 distinct here, 223 matched) have no claim in `published.loss_claims` (join eclipse_loss_to_loss_claims).
* Movement amounts are signed (`PaidIndemnity` min -12,000,000, max 12,000,000). How movements combine into a claim position (sum of movements, or the 465 `IsActive` rows) is not verified here; Gate 1 should confirm.
* All four `Recovery*` columns are 0 on every row.
* `IncidentEndDate`, `CATStartdate`, `CATEnddate`, `lloydscatastrophecode`, `Error_Details` always null.
* `ClaimType` single value (Cargo): no general average code (open question 2).
* `GlobalClientId` matches `client_party.global_party_id`, which is not unique; use the published claim's `client_party_id`.

## Materialization signals

* fan_out: up to 40 movement rows per claim and 86 per policy
