# Tuning plan 06

From iteration 5 eval run `01f1fab1e0441377bd2f673ead5cf17b` (started 2026-12-18T07:08:50Z): tuning 95/105 = 90.5% (+2.9 pp), holdout 23/29 = 79.3% (holdout gap 3.4 pp). Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. 10 tuning failures: 9 carried over, 1 regressed (x-037). `benchmark.asymptote`: not reached (5 plans applied; last deltas -1.90, 2.86 pp; holdout gap 3.45 pp > 2.0 tolerance; not exhausted, MAX_FIX_ITERATIONS 6).

Evidence: eval result details (generated and expected SQL) for every tuning failure in iteration 5; see iterations/05.md triage.

Plan 05 action is kept: b-035 passes and a-046 still passes. No agent-layer change has been made, so the overfitting revert rule does not apply.

MV-first: one ladder step 1 action. No agent instruction or example SQL.

## mv_marine_cargo_loss_ratio_claim_financials

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-037 | Join issue | 1 | To check whether policies with no client assigned appear in the claim detail, the agent filtered this view on `Client Party ID` IS NULL. That id has no nulls in this view (policy view `Client Party ID` comment), so the check can never find those policies; the expected answer links them by `Policy Number` IN (policy view `Client Name` = 'Unassigned'). Add to the claim view `Client Party ID` comment: never null here; to check whether unassigned (nil-claim) policies appear in the claim detail, filter `Policy Number` IN the policy numbers from mv_marine_cargo_loss_ratio_policy where `Client Party ID` IS NULL, never `Client Party ID` IS NULL on this view. | x-037 passes; x-030 keeps passing | applied | x-037 passes in eval 01f1fab7b30419c891eb798cfcad7c99; x-030 still passes |
| x-027, x-041 | Benchmark defect candidate | none | Unchanged from plan 04 (unrequested columns). | none (not tuned) | planned | not tuned; outcome in iterations/06.md |

## mv_marine_cargo_loss_ratio_policy

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-006 | Benchmark defect candidate | none | Unchanged from plan 05 (premium and policy count not asked for). | none (not tuned) | planned | not tuned; outcome in iterations/06.md |
| x-032 | Benchmark defect candidate | none | View choice for outstanding reserve by UW year varies run to run (b-032 passed in iteration 5, x-032 did not); a-022 vs b-032 conflict raised with the owner. | none (not tuned) | planned | not tuned; outcome in iterations/06.md |
| x-007, x-009, x-010, x-036 | Benchmark defect candidate | none | Unchanged from plan 04 (column-only differences). | none (not tuned) | planned | not tuned; outcome in iterations/06.md |

## benchmark (owner)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-003 | Benchmark defect candidate | none | 0 vs NULL convention conflict (see plan 04). | none (not tuned) | planned | not tuned; outcome in iterations/06.md |

## Exhaustion record

* No open exhaustion record. No agent instruction or example SQL so far.

## Totals

10 tuning-split failures: Join issue 1 (x-037), Benchmark defect candidate 9 (x-003, x-006, x-007, x-009, x-010, x-027, x-032, x-036, x-041). The remaining misses are benchmark conventions or unrequested columns; the owner's decisions on the open benchmark requests are what would move the curve. Plan 06 is the last plan before `MAX_FIX_ITERATIONS` (6): if the asymptote is not reached after it, `asymptote` reports exhausted and the owner decides.
