# Profile: crb_we_marine_uat.dev_ethan_lee_published_v2.fact_policy_loss_ratio

* Rows: 219 | Size: n/a (materialized view; DESCRIBE DETAIL not supported) | Files: n/a | Figures: exact
* Grain: one row per policy (USD), including the 10 nil-claim policies | Primary key: policy_id (verified by pattern C, 0 duplicates; policy_number also unique) | Role: fact (policy-grain aggregate)
* Update cadence: pipeline-managed materialized view, refresh schedule MANUAL; last refresh 2026-12-16T14:58:36Z, type RECOMPUTED (DESCRIBE TABLE EXTENDED refresh information; DESCRIBE HISTORY is not supported on materialized views)
* Table comment: premium and claim totals for loss ratios. Nil-claim policies carry 0 claim amounts and a null client_party_id (shown as Unassigned). Ratios are computed by the metric views.

## Columns
| column | type | null_rate | distinct | uniqueness_ratio | role (key, fk, measure, dimension, date, text) | comment |
|---|---|---|---|---|---|---|
| policy_id | bigint | 0.0 | 219 | 1.0 | key | dim_policy.policy_id (one_to_one) |
| policy_number | string | 0.0 | 219 | 1.0 | key | alternate key |
| underwriting_year | int | 0.0 | 6 | 0.027 | dimension | 2021-2026; equals dim_policy on all rows |
| client_party_id | bigint | 0.0457 | 43 | 0.196 | fk | dim_client.party_id; null for the 10 nil-claim policies |
| gross_premium_usd | decimal | 0.0 | 3 | 0.014 | measure | written premium USD; equals dim_policy.gross_premium_usd on all rows |
| incurred_gross_usd | decimal | 0.0 | 209 | 0.954 | measure | sum over the policy's claims |
| incurred_net_usd | decimal | 0.0 | 209 | 0.954 | measure | = incurred_gross_usd (no recoveries) |
| paid_usd | decimal | 0.0 | 209 | 0.954 | measure | |
| outstanding_usd | decimal | 0.0 | 3 | 0.014 | measure | |
| incurred_general_average_usd | decimal | 0.0 | 2 | 0.009 | measure | general average incurred |
| incurred_excl_general_average_usd | decimal | 0.0 | 209 | 0.954 | measure | incurred_gross_usd minus general average |
| claim_count | bigint | 0.0 | 5 | 0.023 | measure | distinct claims per policy (0-4) |

## Value distributions
* underwriting_year: 2021 42, 2022 43, 2023 44, 2024 44, 2025 44, 2026 2.
* gross_premium_usd: 500,000 214, 1,000,000 4, 25,000,000 1; sum 136,000,000 (= dim_policy).
* incurred_gross_usd / incurred_net_usd: min 0, max 20,431,374.50, sum 25,233,969.99 (= fact_claim_financial incurred_gross_usd total). paid_usd sum 25,158,569.99; outstanding_usd sum 75,400 (2 non-zero: 50,000 and 25,400).
* incurred_general_average_usd: 0 218, 92,000 1. incurred_excl_general_average_usd sum 25,141,969.99.
* claim_count: 0 10, 1 201, 2 3, 3 4, 4 1; sum 223 (= distinct claims in fact_claim_financial).
* By underwriting year (premium / incurred USD): 2021 45.5M / 21.09M; 2022 22.0M / 0.77M; 2023 22.5M / 1.06M; 2024 22.5M / 1.47M; 2025 22.5M / 0.85M; 2026 1.0M / 0.

## Keys and joins
| column | references | orphan_rate | verified_cardinality |
|---|---|---|---|
| policy_id | dim_policy.policy_id | 0.0 | one_to_one |
| client_party_id | dim_client.party_id | 0.0 (10 null keys) | many_to_one (max 5 policies per party) |
| policy_id | referenced by fact_claim_financial.policy_id | 0.0 (claim side) | many_to_one (claim fact to this table); 10/219 policies unreferenced |

## Coded values
* No code-like string columns. claim_count values listed above.

## Lineage
upstream_tables 2, downstream_tables 0, entity_types 1, last_seen 2026-12-16 (system.access.table_lineage, last 90 days; counts only).

## Usage
queries_30d 2, users_30d 1. Common join/filter columns: skipped (usage sample not diverse: 1 distinct query shapes). New table (created 2026-12-16).

## Data quality flags
* client_party_id null on 10 nil-claim policies (4.57%): client-level loss ratios need an `Unassigned` bucket or the premium of those policies is lost from client totals (5,000,000 of 136,000,000 premium).
* No conveyance column: premium is per policy and 8 policies have claims on both conveyances, so loss ratio by conveyance has no premium denominator at that grain (design decision for metric views).
* Ratios are not stored; metric views compute ratio = sum(incurred) / sum(premium) (never average per-policy ratios).
* incurred_net_usd = incurred_gross_usd (recoveries all 0).
* 2026 underwriting year is immature (2 policies, no claims).

## Materialization signals
* Already a policy-grain pre-aggregate (materialized). fan_out if joined from fact_claim_financial; use it as the loss ratio source directly.
* hot_table (tie: all 4 published tables have queries_30d 2).
