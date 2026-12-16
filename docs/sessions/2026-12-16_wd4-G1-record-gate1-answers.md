# Wave d4, session G1: Record Gate 1 answers (run 840386869272664)

## Outcome
Gate 1 (design) round 1 is complete and approved, so its answers are recorded in `reviews/decisions.yaml`. Status: pass.

## What was checked
* Git folder on `genie-build-marine_lr_v2`, head 4651196aeb6a (commit "Gate 1 answers", pulled by the wave d4 sync).
* Latest round: `reviews/gate1-design/round-1/questions.yaml` (only round). It validates against `review_questions.schema.json`; all 14 questions answered; every `choice` answer is one of its options; the two `data_gap` answers are `proceed_without` (no location needed); `sign_off` has approve true, answered_by ethan.lee@databricks.com, answered_on 2026-12-16. Comment: "Test run: accepted all recommendations; conveyance and earned premium data not provided yet."

## Changes
* Created `reviews/decisions.yaml` (did not exist before): version 1, 14 decisions, one per answered question, each with question, answer, answered_by, answered_on, affects and `source: {kind: review, gate: design, round: 1, file: reviews/gate1-design/round-1/questions.yaml}`. No `note` fields (all notes null). No `supersedes` (first round).
* `source_table_scope` answer = the 7 included tables: published.claim_policy, published.loss_claims, published.loss_claims_financial_detail, raw.pas_policy, raw.client_party, raw.fx_rates, raw.eclipse_loss (5 report/evidence tables excluded). No `cross_system_joins` question in this round.
* Did not edit any `joins.json`.

## Decisions recorded
| id | answer |
| --- | --- |
| failed_join_eclipse_loss_to_client_party | accept |
| eclipse_unmatched_claims | accept |
| conveyance_source | risk_location_label |
| conveyance_data | proceed_without |
| general_average_rule | description_text_published_or_eclipse |
| recoveries_basis | booked_recoveries_published_recovered_total |
| premium_basis | gross_premium_as_written_premium |
| earned_premium_data | proceed_without |
| original_currency_loss_ratio | original_currency_amounts_usd_ratio_only |
| fx_rate_type | ECLIPSE |
| fx_conversion_date | valuation_date |
| underwriting_year_rule | year_of_policy_inception |
| nil_claim_policy_client | unassigned |

## Checks
* Ledger validates against `decisions.schema.json` (Draft 2020-12, format checker): 0 errors. Schema read from the wtw-agentic-de SDK source (`genie_ontology_modeled_knowledge_sdk/schemas/`).
* Cross-check sheet vs ledger: 14 questions, 14 entries, ids, questions, answers and affects identical, no extra ids.

## Requests
None.
