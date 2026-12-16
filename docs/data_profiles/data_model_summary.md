# Data Model Summary — marine_cargo_loss_ratio

Written by session 04 (wave d2, job run 722153674521064). Scope: the 7 tables marked include in `docs/scope/proposed_scope.md` (manifest scope; the 5 excluded tables are not profiled). All figures exact (largest table 30,312 rows, below the 10M sampling threshold). Read-only SQL on serverless. One source system: `Claims and policy sources`, so every join is `within_system`; cross-system proofs are session 22's.

## Tables
| table | rows | grain | primary_key | role | profile |
|---|---|---|---|---|---|
| crb_we_di_uat.published.claim_policy | 219 | one row per PAS policy (policy register, including nil-claim policies) | claim_policy_id | bridge | [claim_policy](claim_policy.md) |
| crb_we_di_uat.published.loss_claims | 223 | one row per claim (broker claim number) | claim_id | fact | [loss_claims](loss_claims.md) |
| crb_we_di_uat.published.loss_claims_financial_detail | 447 | one row per claim participation financial position (claim x participation, native currency) | loss_claims_financial_detail_id | fact | [loss_claims_financial_detail](loss_claims_financial_detail.md) |
| crb_we_di_uat.raw.pas_policy | 219 | one row per policy | policy_id | dimension | [pas_policy](pas_policy.md) |
| crb_we_di_uat.raw.client_party | 48 | one row per client party | party_id | dimension | [client_party](client_party.md) |
| crb_we_di_uat.raw.fx_rates | 30312 | one row per currency, rate type and effective date | currency_code, rate_type, effective_date | reference | [fx_rates](fx_rates.md) |
| crb_we_di_uat.raw.eclipse_loss | 4553 | one row per claim movement per participation (Eclipse loss record) | LossId | fact | [eclipse_loss](eclipse_loss.md) |

## Entity-relationship diagram

Not drawn by hand (plan 04). Generated from `docs/data_profiles/joins.json` with `wtw-agentic-de erd`.

## Joins
| left | right | keys | verified_cardinality | orphan_rate | query_used |
|---|---|---|---|---|---|
| crb_we_di_uat.published.loss_claims | crb_we_di_uat.published.claim_policy | claim_policy_id = claim_policy_id | many_to_one | 0.0 | WITH l AS (SELECT `claim_policy_id` AS k0, count(*) AS n FROM crb_we_di_uat.published.loss_claims GROUP BY k0), r AS (SELECT `claim_policy_id` AS k0, count(*) AS n FROM crb_we_di_uat.published.claim_policy GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.published.claim_policy | crb_we_di_uat.raw.pas_policy | pas_policy_id = policy_id | one_to_one | 0.0 | WITH l AS (SELECT `pas_policy_id` AS k0, count(*) AS n FROM crb_we_di_uat.published.claim_policy GROUP BY k0), r AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_di_uat.raw.pas_policy GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.published.claim_policy | crb_we_di_uat.raw.pas_policy | policy_number = policy_number | one_to_one | 0.0 | WITH l AS (SELECT `policy_number` AS k0, count(*) AS n FROM crb_we_di_uat.published.claim_policy GROUP BY k0), r AS (SELECT `policy_number` AS k0, count(*) AS n FROM crb_we_di_uat.raw.pas_policy GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.published.loss_claims | crb_we_di_uat.raw.client_party | client_party_id = party_id | many_to_one | 0.0 | WITH l AS (SELECT `client_party_id` AS k0, count(*) AS n FROM crb_we_di_uat.published.loss_claims GROUP BY k0), r AS (SELECT `party_id` AS k0, count(*) AS n FROM crb_we_di_uat.raw.client_party GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.published.loss_claims_financial_detail | crb_we_di_uat.published.loss_claims | claim_id = claim_id | many_to_one | 0.0 | WITH l AS (SELECT `claim_id` AS k0, count(*) AS n FROM crb_we_di_uat.published.loss_claims_financial_detail GROUP BY k0), r AS (SELECT `claim_id` AS k0, count(*) AS n FROM crb_we_di_uat.published.loss_claims GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.raw.eclipse_loss | crb_we_di_uat.published.loss_claims | BrokerClaimNumber = broker_claim_number | many_to_one | 0.018 | WITH l AS (SELECT `BrokerClaimNumber` AS k0, count(*) AS n FROM crb_we_di_uat.raw.eclipse_loss GROUP BY k0), r AS (SELECT `broker_claim_number` AS k0, count(*) AS n FROM crb_we_di_uat.published.loss_claims GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.raw.eclipse_loss | crb_we_di_uat.raw.pas_policy | PASPolicyId = policy_id | many_to_one | 0.0 | WITH l AS (SELECT `PASPolicyId` AS k0, count(*) AS n FROM crb_we_di_uat.raw.eclipse_loss GROUP BY k0), r AS (SELECT `policy_id` AS k0, count(*) AS n FROM crb_we_di_uat.raw.pas_policy GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.raw.eclipse_loss | crb_we_di_uat.raw.pas_policy | PolicyNumber = policy_number | many_to_one | 0.0 | WITH l AS (SELECT `PolicyNumber` AS k0, count(*) AS n FROM crb_we_di_uat.raw.eclipse_loss GROUP BY k0), r AS (SELECT `policy_number` AS k0, count(*) AS n FROM crb_we_di_uat.raw.pas_policy GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.raw.eclipse_loss | crb_we_di_uat.raw.client_party | GlobalClientId = global_party_id | many_to_many | 0.0 | WITH l AS (SELECT `GlobalClientId` AS k0, count(*) AS n FROM crb_we_di_uat.raw.eclipse_loss GROUP BY k0), r AS (SELECT `global_party_id` AS k0, count(*) AS n FROM crb_we_di_uat.raw.client_party GROUP BY k0) SELECT max(l.n) AS max_left_rows_per_key, max(r.n) AS max_right_rows_per_key, count(*) AS matched_keys FROM l JOIN r ON l.k0 = r.k0 |
| crb_we_di_uat.published.loss_claims_financial_detail | crb_we_di_uat.raw.fx_rates | currency_code = currency_code (as-of: latest effective_date <= valued_as_of; rate_type = 'ECLIPSE') | many_to_one | 0.0 | WITH l AS (SELECT currency_code AS k0, valued_as_of AS d, count(*) AS n FROM crb_we_di_uat.published.loss_claims_financial_detail GROUP BY 1, 2), pick AS (SELECT l.k0, l.d, l.n, max(r.effective_date) AS rd FROM l LEFT JOIN crb_we_di_uat.raw.fx_rates r ON r.currency_code = l.k0 AND r.rate_type = 'ECLIPSE' AND r.effective_date <= l.d GROUP BY l.k0, l.d, l.n), rc AS (SELECT p.k0, p.d, p.n, count(r.currency_code) AS rn FROM pick p LEFT JOIN crb_we_di_uat.raw.fx_rates r ON r.currency_code = p.k0 AND r.rate_type = 'ECLIPSE' AND r.effective_date = p.rd GROUP BY p.k0, p.d, p.n) SELECT sum(n) AS left_rows, sum(CASE WHEN rn = 0 THEN n ELSE 0 END) AS left_orphan_rows, max(n) AS max_left_rows_per_key, max(rn) AS max_right_rows_per_key, count_if(rn > 0) AS matched_keys FROM rc |
| crb_we_di_uat.raw.eclipse_loss | crb_we_di_uat.raw.fx_rates | CurrencyCode = currency_code (as-of: latest effective_date <= MovementDate; rate_type = 'ECLIPSE') | many_to_one | 0.0 | WITH l AS (SELECT CurrencyCode AS k0, MovementDate AS d, count(*) AS n FROM crb_we_di_uat.raw.eclipse_loss GROUP BY 1, 2), pick AS (SELECT l.k0, l.d, l.n, max(r.effective_date) AS rd FROM l LEFT JOIN crb_we_di_uat.raw.fx_rates r ON r.currency_code = l.k0 AND r.rate_type = 'ECLIPSE' AND r.effective_date <= l.d GROUP BY l.k0, l.d, l.n), rc AS (SELECT p.k0, p.d, p.n, count(r.currency_code) AS rn FROM pick p LEFT JOIN crb_we_di_uat.raw.fx_rates r ON r.currency_code = p.k0 AND r.rate_type = 'ECLIPSE' AND r.effective_date = p.rd GROUP BY p.k0, p.d, p.n) SELECT sum(n) AS left_rows, sum(CASE WHEN rn = 0 THEN n ELSE 0 END) AS left_orphan_rows, max(n) AS max_left_rows_per_key, max(rn) AS max_right_rows_per_key, count_if(rn > 0) AS matched_keys FROM rc |

The orphan (pattern D) and unreferenced-key (pattern D2) queries for each equality join are in `joins.json` `query`, after the pattern G query.

Join detail (id, status, unreferenced right keys):

* `loss_claims_to_claim_policy`: proven; max rows per key left 4 / right 1; matched keys 209; unreferenced right keys 10/219 (0.0457). 10 policies have no claim (nil-claim policies); count policies from claim_policy, not through loss_claims.
* `claim_policy_to_pas_policy`: proven; max rows per key left 1 / right 1; matched keys 219; unreferenced right keys 0/219 (0.0). Bridge to premium. Equivalent to the policy_number join (same counts).
* `claim_policy_to_pas_policy_by_number`: proven; max rows per key left 1 / right 1; matched keys 219; unreferenced right keys 0/219 (0.0). Alternative key for claim_policy_to_pas_policy; same 219 matches. Prefer pas_policy_id.
* `loss_claims_to_client_party`: proven; max rows per key left 16 / right 1; matched keys 43; unreferenced right keys 5/48 (0.1042). 5 parties have no claim (3 of the 48 parties are broker offices).
* `financial_detail_to_loss_claims`: proven; max rows per key left 4 / right 1; matched keys 223; unreferenced right keys 0/223 (0.0). Up to 4 financial rows per claim (participations x currency); sum financials before joining to the claim header to avoid fan-out.
* `eclipse_loss_to_loss_claims`: proven; max rows per key left 40 / right 1; matched keys 223; unreferenced right keys 0/223 (0.0). 82 movement rows (4 broker claim numbers: 227 in eclipse_loss vs 223 in loss_claims) have no published claim. The published layer filters them; Gate 1 should confirm why.
* `eclipse_loss_to_pas_policy`: proven; max rows per key left 86 / right 1; matched keys 209; unreferenced right keys 10/219 (0.0457). Movement-level link to premium; 10 policies have no movements (nil-claim).
* `eclipse_loss_to_pas_policy_by_number`: proven; max rows per key left 86 / right 1; matched keys 209; unreferenced right keys 10/219 (0.0457). Alternative key; same counts as PASPolicyId.
* `eclipse_loss_to_client_party`: failed; max rows per key left 342 / right 2; matched keys 43; unreferenced right keys 4/47 (0.0851). client_party.global_party_id is not unique (47 distinct over 48 rows), so a matched key can return 2 parties. Do not use; join eclipse_loss to loss_claims (BrokerClaimNumber) and use loss_claims.client_party_id = client_party.party_id instead.
* `financial_detail_to_fx_rates_asof`: proven; max rows per key left 167 / right 1; matched keys 3; unreferenced right keys n/a (as-of lookup). Rate type ECLIPSE chosen (the rate type claims_stats_policy_summary uses); valuation date valued_as_of (single value 2026-12-10). ECLIPSE rates run to 2026-11-30, so the lookup picks the 2026-11-30 rate. Rate type and date are open questions for Gate 1.
* `eclipse_loss_to_fx_rates_asof`: proven; max rows per key left 138 / right 1; matched keys 61; unreferenced right keys n/a (as-of lookup). Rate type ECLIPSE chosen; transaction date MovementDate. Alternative to the valuation-date conversion.

## Materialization candidates
| table_or_join | signals | suggested dimensions | note |
|---|---|---|---|
| loss_claims_financial_detail -> loss_claims -> claim_policy -> pas_policy (+ client_party, fx_rates) | multi_join, fan_out | underwriting year (pas_policy.inception), client_party_id, currency_code, claim_status_code | Loss ratio path; aggregate financial detail to claim (and claims to policy) before dividing by premium |
| crb_we_di_uat.raw.pas_policy | hot_table, filter_columns | currency_code, risk_covered | Top table by queries_30d (11) |
| crb_we_di_uat.published.loss_claims | hot_table | claim_status_code | queries_30d 7 (tie at the cut-off) |
| crb_we_di_uat.raw.fx_rates | hot_table, filter_columns | rate_type, currency_code | queries_30d 7 (tie at the cut-off); as-of lookup for USD |
| crb_we_di_uat.raw.eclipse_loss | fan_out | CurrencyCode, ParticipationType | Up to 40 movement rows per claim; only needed for recovery split, location and general average text |

## Data quality flags
| table | column | issue | impact on metric views |
|---|---|---|---|
| loss_claims_financial_detail | recovered_* | 0 on every row | Net of recoveries equals gross today |
| eclipse_loss | Recovery* | 0 on every row | No recovery split to show either |
| pas_policy | currency_code | USD on all rows | No original-currency premium; original-currency loss ratio needs a decision (scope open question 3) |
| fx_rates | effective_date | ECLIPSE rates end 2026-11-30, before valuation 2026-12-10 | As-of lookup uses the 2026-11-30 rate |
| client_party | global_party_id | not unique (47 of 48) | Do not join on it; use party_id via loss_claims |
| client_party | is_broker_office | 3 broker offices | Exclude from client dimension |
| eclipse_loss | BrokerClaimNumber | 4 claim numbers (82 rows) not in loss_claims | Published claims are a subset of Eclipse; confirm at Gate 1 |
| loss_claims, eclipse_loss | cause_of_loss_code, ClaimType | single value | No coded general average flag (scope open question 2) |
| loss_claims_financial_detail | (grain) | up to 4 rows per claim | Sum before joining claim to policy |

## Not available

* `DESCRIBE DETAIL` and `DESCRIBE HISTORY` on the 3 materialized views (`EXPECT_TABLE_NOT_VIEW`): size and file counts are n/a; cadence from `information_schema.tables.last_altered`.
* No declared primary or foreign key constraints on any of the 7 tables (`information_schema.table_constraints` empty).
