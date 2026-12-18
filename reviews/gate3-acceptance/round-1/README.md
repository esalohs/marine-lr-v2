# Gate 3 (acceptance) — round 1

Build job run 232485549581409, session 27 (wave a1), 2026-12-18. Answer sheet: [questions.yaml](questions.yaml). Sources: [docs/tuning/tuning_summary.md](../../../docs/tuning/tuning_summary.md), [docs/tuning/iterations/](../../../docs/tuning/iterations/), [docs/tuning/owner_acceptance.md](../../../docs/tuning/owner_acceptance.md), [docs/evaluation/report_simulation_results.md](../../../docs/evaluation/report_simulation_results.md), [docs/registration/registration_results.md](../../../docs/registration/registration_results.md), [reviews/decisions.yaml](../../decisions.yaml).

**Development data.** Every score below was measured on the development (dummy) data in `crb_we_di_uat` and the dev published tables. They are build checks that the semantic layer and agent work, not client results.

## What was built

<a id="assets"></a>

| Asset | Where | State |
|---|---|---|
| Metric view `mv_marine_cargo_loss_ratio_claim_financials` (30 columns) | `crb_we_marine_uat.dev_ethan_lee_semantic_v2` | registered, `METRIC_VIEW` |
| Metric view `mv_marine_cargo_loss_ratio_policy` (23 columns) | `crb_we_marine_uat.dev_ethan_lee_semantic_v2` | registered, `METRIC_VIEW`; materialization `loss_ratio_by_year_client` created |
| UC Pages (glossary) | Discover domain `pages_domain_id` ("development domain") | 22 pages (11 `loss_ratio`, 11 `claims`), all DRAFT |
| Genie Agent `[dev ethan_lee] Marine Cargo Loss Ratio Agent` | space `01f1fa8cf5da18bc8adb48cb692ec77e` (bundle `marine_lr_v2-ontology-genie-agents`, target dev) | deployed, probe passed |
| Published tables (data engineering) | `crb_we_marine_uat.dev_ethan_lee_published_v2`, pipeline `[dev ethan_lee] marine_lr_v2_pipeline` | Gate 2 approved 2026-12-17 |

Registration: smoke test 2/2 and cardinality test 2/2 passed; policy-view gross incurred loss ratio 0.185544 matches the design check (0.1855). SDK 0.1.4.

Pages note: 15 of the 22 terms have same-title pages in other Discover domains (earlier marine builds); they were not touched (see `docs/pages/pages_dry_run.md`).

## Benchmark score per iteration

<a id="benchmark"></a>

Benchmark: 134 questions (105 tuning, 29 holdout), frozen after the baseline.

| Iteration | Tuning | Holdout | Eval run |
|---|---|---|---|
| 0 baseline | 78/105 = 74.3% | 23/29 = 79.3% | 01f1fa91d4e51add943fade8660a4bbc |
| 1 | 81/105 = 77.1% | 22/29 = 75.9% | 01f1fa983ae114a8a036f671c8a236a3 |
| 2 | 82/105 = 78.1% | 24/29 = 82.8% | 01f1fa9eea361bf19efa9b018b2507fc |
| 3 | 94/105 = 89.5% | 24/29 = 82.8% | 01f1faa5ee2d1961a18ea6879e289a5c |
| 4 | 92/105 = 87.6% | 23/29 = 79.3% | 01f1faac0d841024a4404e61fc0adc31 |
| 5 | 95/105 = 90.5% | 23/29 = 79.3% | 01f1fab1e0441377bd2f673ead5cf17b |
| 6 | 92/105 = 87.6% | 24/29 = 82.8% | 01f1fab7b30419c891eb798cfcad7c99 |

* Stop rule `benchmark.asymptote` after iteration 6: not reached, exhausted (6 plans; last deltas +2.86 / -2.86 pp; holdout gap 0.0 pp).
* The owner accepted the iteration 6 curve in `docs/tuning/owner_acceptance.md` (2026-12-18): since iteration 3 the curve moves within +/- 3 questions with no trend (run-to-run variation), and the holdout is at its best.
* All 20 tuning changes were in the metric view layer (ladder steps 1, 2, 5, 6). No glossary change, no agent instruction, no agent example SQL.

## Remaining failures by class

<a id="remaining-failures"></a>

Iteration 6, tuning split: 13 failures (holdout failures are not listed by the tuning stage).

| Class | IDs | Question in this sheet |
|---|---|---|
| Benchmark defect candidate: unrequested or column-only differences | x-006, x-007, x-009, x-027, x-036, x-041, b-014 | one `finding` each, plus `unrequested_columns_rule` |
| Benchmark defect candidate: 0 vs NULL convention | x-003 | `finding` + `zero_vs_null_convention` |
| Benchmark defect candidate: conflicting expectations (claim vs policy view for outstanding reserve by UW year) | a-022, b-032 | one `finding` each + `outstanding_reserve_view` |
| Ambiguity | a-043 | `choice` `a_043_total_without_currency_split` |
| Filter / edge (run-to-run variation, passed in iteration 5) | a-018 | none (not an owner question) |
| Not triaged (passed in iteration 5) | x-018 | none (not an owner question) |

### Benchmark defect candidates

<a id="benchmark-defects"></a>

* **x-006** "What is the loss ratio on the policies that still have an open claim?" — filter and shared values correct; differs only by premium / policy count columns the question does not name.
* **x-007** "How much premium did we write on policies that suffered a general average loss, and what loss ratio did those policies run?" — column-only difference: an expected column the question does not name is missing (tuning plan 03).
* **x-009** "For policies with at least one claim on the Canada to Finland voyage, what's the total premium and the incurred loss ratio?" — column-only difference.
* **x-027** "For the claims that are still open, when do their policies expire and how much is reserved on each?" — policy, expiry and reserve match; only the expected open-claim count column is missing.
* **x-036** "For policies written in 2026, what's the loss ratio so far and how many claims show up in the claim detail?" — column-only difference.
* **x-041** "By underwriting year, compare net incurred from the policy totals with net incurred from the claim detail, and show net incurred and paid on dollar-denominated claims in their own currency." — unrequested columns.
* **b-014** "What is the loss ratio for each client party id?" — the agent added an unrequested `Client Name` column and a `Client Party ID IS NOT NULL` filter (passed in iteration 5).
* **x-003** "By underwriting year, put written premium beside the incurred losses on the Canada to Finland route." — differs on the 0 vs NULL convention for "no value" results; not tunable without an owner decision.
* **a-022** "How does the outstanding reserve in USD trend across underwriting years?" expects the claim-detail view; **b-032** "What is the OS by UW year?" expects the policy-totals view. The agent alternates between the two views across runs; both failed in iteration 6 (open owner request since session 15).

Meaning of a `finding` answer for a benchmark defect: `fix` = correct the benchmark expectation (requires a new baseline); `accept` = keep the benchmark as written and accept the failure; `investigate` = more analysis before deciding.

### Ambiguity

<a id="ambiguity"></a>

**a-043** "What is the total gross incurred loss in original currency across all claims, without splitting by currency?" The benchmark expects one sum of original-currency amounts across EUR, GBP and USD; the agent grouped by `Currency Code`. A sum across currencies is not a monetary amount; Gate 1 decision `original_currency_loss_ratio` = `original_currency_amounts_usd_ratio_only` shows original-currency amounts per currency.

## Report simulation

<a id="report-simulation"></a>

Session 18 ran 4 persona reports (33 turns) against the agent, with ground truth computed independently from the source tables before each conversation started.

| Report | Turns | Pass | Fail | Score |
|---|---|---|---|---|
| r1_underwriting_year_review | 9 | 9 | 0 | 100.0% |
| r2_client_review | 8 | 7 | 1 | 87.5% |
| r3_currency_claims | 8 | 8 | 0 | 100.0% |
| r4_conveyance_general_average | 8 | 8 | 0 | 100.0% |
| Overall | 33 | 32 | 1 | 97.0% (target 80%) |

<a id="r2-t06"></a>

**Failed answer r2-t06** "Are any claims booked to broker offices rather than real clients?" Ground truth 0; the agent counted distinct client names and party ids (43, 43, 223 claims) and did not check `client_party.is_broker_office`. The text leaned to "no" but did not establish it. Backlog: expose a broker-office flag, or document that broker offices are never clients.

Observation (not graded): the first-turn answer description in all four conversations began with an unrelated restatement although the SQL and result were correct.

## Earlier gate answers that shaped the result

<a id="earlier-gates"></a>

From `reviews/decisions.yaml` (Gate 1, round 1, answered 2026-12-16) and Gate 2 (round 1, approved 2026-12-17, no questions):

| Decision | Answer | Effect on the semantic layer |
|---|---|---|
| source_table_scope | 7 tables included, 5 excluded | sources of the published tables |
| failed_join_eclipse_loss_to_client_party | accept | client comes from `loss_claims.client_party_id` |
| eclipse_unmatched_claims | accept | 4 Eclipse claims quarantined, not in the views |
| conveyance_source | risk_location_label | `Conveyance` has 2 values (Canada to Finland, Fictional Harbour Terminal) |
| conveyance_data | proceed_without | no vessel / voyage data |
| general_average_rule | description_text_published_or_eclipse | 1 general average claim (92,000.00 USD) |
| recoveries_basis | booked_recoveries_published_recovered_total | recoveries are 0, net = gross |
| premium_basis | gross_premium_as_written_premium | loss ratio over written premium (136,000,000.00 USD) |
| earned_premium_data | proceed_without | no earned-premium loss ratio |
| original_currency_loss_ratio | original_currency_amounts_usd_ratio_only | ratios in USD only (relevant to a-043) |
| fx_rate_type | ECLIPSE | USD conversion |
| fx_conversion_date | valuation_date | rate on or before 2026-12-10 |
| underwriting_year_rule | year_of_policy_inception | `Underwriting Year` |
| nil_claim_policy_client | unassigned | 10 nil-claim policies (5,000,000.00 USD) have NULL `Client Party ID` (relevant to b-014) |

## What you are asked to do

Answer every question in `questions.yaml` (choices, findings, and the free-text field for any other change), then fill in `sign_off`: `approve: true` to accept the build, or `approve: false` with a `comment` to run another round. Settling the benchmark conventions may change the benchmark and need a new baseline before a production release (as noted in `owner_acceptance.md`).
