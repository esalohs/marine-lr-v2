# Tuning summary: marine_cargo_loss_ratio agent

Genie space 01f1fa8cf5da18bc8adb48cb692ec77e. Benchmark: 134 questions (105 tuning, 29 holdout; splits from `benchmark.assign_splits`, identical to docs/tuning/splits.json), frozen after the baseline. SDK 0.1.4. Written by session 17 (wave 13), build run 929557016731074.

## Stop rule

`benchmark.asymptote` after iteration 6: {"reached": false, "reason": "tuning accuracy still improving: last 2 deltas [2.8572, -2.8572] pp (each must be < 1.0); 6 tuning plans applied without reaching the asymptote", "fix_iterations": 6, "last_deltas_pp": [2.8572, -2.8572], "holdout_gap_pp": 0.0, "exhausted": true}

The asymptote is **not reached** and tuning is **exhausted** (6 plans applied, MAX_FIX_ITERATIONS 6). Tuning accuracy oscillates between 87.6% and 90.5% over iterations 3-6 (deltas +11.4, -1.9, +2.9, -2.9 pp), which is run-to-run variation of the Genie agent on the same semantics, not a trend. The holdout is at its best (82.8%, gap 0.0 pp). The owner decides whether to append iterations or to accept the curve by committing docs/tuning/owner_acceptance.md (date, the asymptote output above, why). This session does not write that file.

**Owner acceptance (build run 232485549581409):** the owner committed docs/tuning/owner_acceptance.md (commit fea0531, dated 2026-12-18) accepting the iteration 6 curve. Its recorded `benchmark.asymptote` output is identical to the output above, re-run by session 17 on 2026-12-18 over the unchanged accuracy_history.json (7 entries). Tuning ends at iteration 6; no further iterations.

## Accuracy curve

| Iteration | Label | Tuning | Holdout | Eval run |
|---|---|---|---|---|
| 0 | baseline | 78/105 = 74.3% | 23/29 = 79.3% | 01f1fa91d4e51add943fade8660a4bbc |
| 1 | iteration_01 | 81/105 = 77.1% | 22/29 = 75.9% | 01f1fa983ae114a8a036f671c8a236a3 |
| 2 | iteration_02 | 82/105 = 78.1% | 24/29 = 82.8% | 01f1fa9eea361bf19efa9b018b2507fc |
| 3 | iteration_03 | 94/105 = 89.5% | 24/29 = 82.8% | 01f1faa5ee2d1961a18ea6879e289a5c |
| 4 | iteration_04 | 92/105 = 87.6% | 23/29 = 79.3% | 01f1faac0d841024a4404e61fc0adc31 |
| 5 | iteration_05 | 95/105 = 90.5% | 23/29 = 79.3% | 01f1fab1e0441377bd2f673ead5cf17b |
| 6 | iteration_06 | 92/105 = 87.6% | 24/29 = 82.8% | 01f1fab7b30419c891eb798cfcad7c99 |

Accuracy targets are recorded, not gated. `Summary.passes_gate` is reported by the SDK only.

## Changes by ladder step

Ladder step counts over all plans: {1: 15, 2: 1, 5: 2, 6: 2}. Every change is in the metric view layer (steps 1, 2, 5, 6). No glossary/UC Page change (step 8), no agent text instruction (step 9) and no agent example SQL (step 10): the agent file ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json was last modified 2026-12-18T03:18Z, before the baseline evaluation. Instructions added: 0. Example SQL added: 0. No exhaustion record was needed.

| Iteration | Step | View | Change | Questions |
|---|---|---|---|---|
| 1 | 6 | mv_marine_cargo_loss_ratio_policy | query source with policy-grain claim flags; dims Has Open Claim, Has General Average Claim, Claim Conveyances | x-006, x-007, x-009, x-010 |
| 1 | 5 | mv_marine_cargo_loss_ratio_policy | Client Party ID COALESCE to 'Unassigned' | b-014 |
| 1 | 1 | mv_marine_cargo_loss_ratio_claim_financials | comments on Average Claim Severity (USD), Recoveries (USD), view comment (claim detail vs policy totals) | a-032, a-044, x-025, x-027, x-032 |
| 1 | 1 | both | view comments: combine per view on shared dimension with FULL OUTER JOIN and zero-fill (2026 has no claims) | x-001, x-003, x-004, x-005, x-012, x-022, x-029, x-031, x-033, x-036, x-038, x-041, x-042 |
| 1 | 6 | mv_marine_cargo_loss_ratio_claim_financials | measure Outstanding Share of Incurred Loss (fraction, percentage format) | x-015 |
| 1 | 2 | mv_marine_cargo_loss_ratio_claim_financials | synonyms on Gross Incurred Loss All Conveyances (USD) | x-040 |
| 2 | 5 | mv_marine_cargo_loss_ratio_policy | revert Client Party ID COALESCE to source.client_party_id; comment: null for nil-claim policies, keep null group | b-037, x-030, b-014 |
| 2 | 1 | mv_marine_cargo_loss_ratio_policy | comments: Average Claim Severity NULL not 0; Has Open Claim filters policies only; Claim Conveyances exact array_contains; Outstanding Claim Reserve redirect to claim detail | b-035, x-027, x-009, x-032 |
| 2 | 1 | both | Underwriting Year and Client Name comments: per-view CTE, FULL OUTER JOIN USING, COALESCE claim values to 0; top N with LIMIT | x-001, x-004, x-005, x-013, x-022, x-031, x-036, x-038, x-042, x-043 |
| 2 | 1 | mv_marine_cargo_loss_ratio_claim_financials | comments: Conveyance exact match and full-year premium; Claim Status one row per status; Currency Code exact code; FX Rate Date claim count + policy totals; Conveyance Share drive from claim rows | x-003, x-018, x-041, x-025, x-040 |
| 3 | 1 | both | narrow zero-fill: Underwriting Year, Client Name and view comments COALESCE only claim counts; other claim-detail values stay NULL; tie-out difference COALESCE inside the difference only | x-011, x-012, x-015, x-019, x-020, x-021, x-029, x-033, x-032, x-043, x-022, x-042 |
| 3 | 1 | mv_marine_cargo_loss_ratio_policy | revert Outstanding Claim Reserve (USD) comment to plan 01 text | b-032 |
| 3 | 1 | mv_marine_cargo_loss_ratio_policy | Client Party ID comment: filter IS NOT NULL in tie-outs against claim detail | x-030 |
| 3 | 1 | mv_marine_cargo_loss_ratio_policy | view comment: severity NULL for nil-claim policies; array_contains example | b-035, x-009 |
| 3 | 1 | both | top N clients LIMIT N: claim Client Name and policy Written Premium (USD) comments | x-005 |
| 3 | 1 | mv_marine_cargo_loss_ratio_claim_financials | Outstanding Claim Reserve (USD): case reserves beside the loss ratio | x-032 |
| 4 | 1 | both | top N clients tie-break by Client Name ascending: policy Written Premium (USD) and Client Name, claim Client Name comments | x-005 |
| 4 | 1 | mv_marine_cargo_loss_ratio_claim_financials | Average Claim Severity (USD): NULL when no claims match; never COALESCE to 0 | a-046 |
| 5 | 1 | mv_marine_cargo_loss_ratio_policy | Average Claim Severity (USD) measure comment: NULL when no claims match the filter; return as is, never COALESCE or CASE WHEN `Claim Count` = 0 THEN 0 | b-035 |
| 6 | 1 | mv_marine_cargo_loss_ratio_claim_financials | claim view Client Party ID comment: never null here; check unassigned policies via Policy Number IN policy-view Client Party ID IS NULL | x-037 |

Reverts: iteration 2 reverted the iteration 1 `Client Party ID` COALESCE (broke b-037, x-030); iteration 3 reverted the iteration 2 `Outstanding Claim Reserve (USD)` comment (b-032).

## Remaining tuning-split failures (iteration 6, 13)

| ID | Category | Ladder steps tried / exhausted |
|---|---|---|
| x-003 | Benchmark defect candidate (0 vs NULL convention) | 1 (iterations 1-2); not tunable without an owner decision |
| x-006 | Benchmark defect candidate (unrequested premium / policy count columns) | 6 (iteration 1); not tuned since plan 04 |
| x-007 | Benchmark defect candidate (column-only difference) | 6 (iteration 1); not tuned since plan 04 |
| x-009 | Benchmark defect candidate (column-only difference) | 6 (iteration 1), 1 (iterations 2-3); not tuned since plan 04 |
| x-027 | Benchmark defect candidate (unrequested columns) | 1 (iterations 1-2); not tuned since plan 04 |
| x-036 | Benchmark defect candidate (column-only difference) | 1 (iterations 1-2); not tuned since plan 04 |
| x-041 | Benchmark defect candidate (unrequested columns) | 1 (iterations 1-2); not tuned since plan 04 |
| a-022, b-032 | Benchmark defect candidate (claim vs policy view for outstanding reserve by UW year; the two expectations conflict) | 1 (b-032: iteration 3 revert; a-022: no change recorded); owner decision |
| b-014 | Benchmark defect candidate (unrequested Client Name column) | 5 (iterations 1-2, reverted); regressed by variation in iteration 6 |
| a-018 | Filter / edge (agent restricted Claim Population values) | none: passed in iteration 5, variation |
| a-043 | Ambiguity (grouped by currency although asked not to) | none: passed in iteration 5, variation |
| x-018 | not triaged (passed in iteration 5) | none |

Iteration 6 fixed x-010, x-032 and x-037 (plan 06 action) and regressed a-018, a-022, a-043, b-014, b-032 and x-018; none of the regressed questions uses the changed `Client Party ID` dimension, so the plan 06 change is kept.

## Owner requests

* Decide the 0 vs NULL convention (x-003), the view for outstanding reserve by UW year (a-022 vs b-032, x-032), and whether unrequested columns should count as misses (x-006, x-007, x-009, x-010, x-027, x-036, x-041, b-014). Those decisions are what would move the curve; the semantics changes are exhausted.
* Curve accepted by the owner in docs/tuning/owner_acceptance.md (2026-12-18). The benchmark decisions above remain open and deferred to before a production release; settling them may change the benchmark and need a new baseline.
