# Tuning plan 05

From iteration 4 eval run `01f1faac0d841024a4404e61fc0adc31` (started 2026-12-18T06:27:09Z): tuning 92/105 = 87.6% (-1.9 pp), holdout 23/29 = 79.3% (holdout gap 3.4 pp). Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. 13 tuning failures: 7 carried over, 6 regressed (b-032, b-035, x-006, x-032, x-039, x-040). `benchmark.asymptote`: not reached (4 plans applied; last deltas 11.43, -1.90 pp; holdout gap 3.45 pp > 2.0 tolerance).

Evidence: eval result details (generated and expected SQL) for every tuning failure in iteration 4; see iterations/04.md triage.

Plan 04 actions are kept: their targets (x-005, a-046) pass, and none of the regressed questions uses the comments they changed (b-035 regressed because the NULL rule is missing from the policy view, not because of the claim view rule). No agent-layer change has been made, so the overfitting revert rule does not apply.

MV-first: one ladder step 1 action. No agent instruction or example SQL.

## mv_marine_cargo_loss_ratio_policy

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| b-035 | Filter / edge | 1 | On the policy view the agent wrapped severity in CASE WHEN `Claim Count` = 0 THEN 0 for nil-claim policies; expected NULL. The policy view `Average Claim Severity (USD)` measure comment has no NULL rule (only the view comment does). Add the claim view sentence: NULL when no claims match the filter; return the measure as is, never COALESCE or CASE it to 0. | b-035 passes; a-046 keeps passing | applied | iteration 5 (eval 01f1fab1e0441377bd2f673ead5cf17b): b-035 passes, a-046 still passes; kept |
| x-006 | Benchmark defect candidate | none | The agent used `Has Open Claim` = true (the dimension built for this in plan 01) and returned only the loss ratio; the expected answer adds written premium and policy count, which the question does not ask for. | none (not tuned) | applied | not tuned; still failing in iteration 5 |
| x-032, b-032 | Benchmark defect candidate | none | View choice for outstanding reserve by UW year varies from run to run (both passed in iteration 3, no related comment changed in iteration 4). This is the same conflict as a-022 vs b-032, already raised with the owner. | none (not tuned) | applied | not tuned; iteration 5: b-032 passes, x-032 still failing (variation) |
| x-007, x-009, x-010, x-036 | Benchmark defect candidate | none | Unchanged from plan 04 (column-only differences). | none (not tuned) | applied | not tuned; all four still failing in iteration 5 |

## mv_marine_cargo_loss_ratio_claim_financials

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-039 | Benchmark defect candidate | none | GA incurred NULL for clients with no 2021 claims; expected COALESCE to 0. This is the 0 vs NULL convention conflict (x-003 vs x-022/x-041/x-042/x-043); the views follow NULL (plan 03). | none (not tuned) | applied | not tuned; passes in iteration 5 (variation) |
| x-040 | Benchmark defect candidate | none | Loss ratio and conveyance share returned; the expected answer also has `Gross Incurred Loss All Conveyances (USD)`, which the question does not ask for. | none (not tuned) | applied | not tuned; passes in iteration 5 (variation) |
| x-027, x-041 | Benchmark defect candidate | none | Unchanged from plan 04 (unrequested columns). | none (not tuned) | applied | not tuned; both still failing in iteration 5 |

## benchmark (owner)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-003 | Benchmark defect candidate | none | 0 vs NULL convention conflict (see plan 04). | none (not tuned) | applied | not tuned; still failing in iteration 5 |
| a-043, a-022 | Benchmark defect / candidate | none | Passed in iteration 4 by run-to-run variation; expectations are unchanged (see plan 04). | none (not tuned) | applied | not tuned; both pass in iteration 5 |

## Exhaustion record

* x-005 closed in iteration 4 (passes after step 1).
* No open exhaustion record. No agent instruction or example SQL so far.

## Totals

13 tuning-split failures: Filter / edge 1 (b-035), Benchmark defect candidate 12 (x-003, x-006, x-007, x-009, x-010, x-027, x-032, b-032, x-036, x-039, x-040, x-041). Most of the remaining misses are run-to-run variation or benchmark convention conflicts, so they are not tunable; the owner's decisions on the open benchmark requests are what would move the curve.
