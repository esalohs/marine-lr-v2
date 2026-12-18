# Tuning plan 03

From iteration 2 eval run `01f1fa9eea361bf19efa9b018b2507fc` (started 2026-12-18T04:53:06Z): tuning 82/105 = 78.1%, holdout 24/29 = 82.8%. Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. 23 tuning failures: 13 carried over from plan 02 and 10 regressed in iteration 2.

Evidence: eval result details (generated and expected SQL plus result rows). Every regressed row was compared on all rows. For x-022, x-041, x-042 and x-043 only the first 3 differing rows were inspected; those rows are marked *partial* and the next session must compare all rows before applying their action.

MV-first: every action is at ladder step 1 (comment). b-035, x-005 and x-009 have one iteration where a step 1 comment was not followed. The exhaustion record below starts here; a step 9 agent instruction is allowed only if they still fail after the plan 03 comments (two iterations of MV evidence).

## both views (cross-view combination)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-011, x-012, x-015, x-019, x-020, x-021, x-029, x-033, x-032 | Filter / edge | 1 (narrow) | Plan 02 dimension comments say "COALESCE the claim-detail values to 0". In all rows of each of these, the only difference is a ratio, average, reserve or original-currency value zero-filled on a no-claim row (2026, or a client with no claims) where expected is NULL. Narrow the `Underwriting Year` and `Client Name` comments in both views: zero-fill only claim counts (Claim Count, Open Claim Count) and tie-out differences; leave every other claim-detail value as the measure returns it (NULL). Risk: x-003 and x-004 now pass with zero-filled values; re-check them. | the 9 rows pass; x-001, x-004, x-013, x-031, x-036, x-038 keep passing | planned | |
| x-043 (partial) | Filter / edge | 1 | In the inspected rows, detail GA incurred is zero-filled where expected is NULL; column order also differs. Same narrowing as above. | question answered from the right view and grain | planned | |
| x-022 (partial), x-042 (partial) | Benchmark defect candidate | none | Row counts match. In the inspected rows the values match and only the column order differs. Compare all rows; if only order differs, report to the owner as benchmark_defect. | none (not tuned) | planned | |

## mv_marine_cargo_loss_ratio_policy

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| b-032 | Ambiguity | 1 (revert) | Regressed. The agent took OS by year from claim detail (5 rows, no 2026); expected uses the policy view (6 rows). Likely cause: the plan 02 comment on policy `Outstanding Claim Reserve (USD)` sending case reserves to claim detail. Revert that comment to the plan 01 text. x-032 then needs its own route; keep the claim-detail hint only in the claim view's `Outstanding Claim Reserve (USD)` comment ("case reserves beside the loss ratio"). | b-032 passes; x-032 keeps the claim-detail route | planned | |
| x-030 | Filter / edge | 1 | The one extra row is the NULL `Client Party ID` group (5,000,000 premium, 0 claims); expected excludes it. Add to the `Client Party ID` comment: in reconciliation or tie-outs against claim detail by Client Party ID, filter `Client Party ID` IS NOT NULL on the policy side; keep the null group only in premium-per-client answers (b-014, b-037 keep passing). | x-030 passes; b-014, b-037 keep passing | planned | |
| b-035 | Filter / edge | 1 (exhaustion record) | Plan 02 comment (return NULL, do not substitute 0) not followed: the agent again writes `CASE WHEN Claim Count = 0 THEN 0`. Restate it in the view comment's nil-claim sentence as well. If it still fails in iteration 3: step 9 instruction. | question answered from the right view and grain | planned | |
| x-009 | Filter / edge | 1 (exhaustion record) | Plan 02 array_contains comment not followed (agent uses `array_join(...) ILIKE`). Values match; the `Policy Count` column is missing (benchmark_defect candidate on the column). Put the array_contains example in the view comment too. | question answered from the right view and grain | planned | |
| x-006, x-007, x-010 | Benchmark defect candidate | none | Filters correct and shared values match (x-010 on iteration 2 rows; x-006, x-007 on iteration 1 and 2 single rows). Only a column the question does not name is missing (Policy Count, premium, GA incurred). | none (not tuned) | planned | |
| x-027 | Benchmark defect candidate | none | Route fixed in plan 02; both rows match on policy, expiry and reserve. Only the expected open-claim count column is missing. | none (not tuned) | planned | |

## mv_marine_cargo_loss_ratio_claim_financials

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-005 | Filter / edge | 1 (exhaustion record) | The plan 02 Client Name comment (LIMIT, not RANK) is in the policy view only; the agent still uses RANK() <= 5 and returns 42 rows (expected 5). Add "top N clients: ORDER BY ... LIMIT N" to the claim view's `Client Name` comment and to the policy `Written Premium (USD)` comment. | question answered from the right view and grain | planned | |
| x-041 (partial) | Benchmark defect candidate | none | In the inspected rows the values match; the expected policy and detail recoveries columns are not named in the question. | none (not tuned) | planned | |

## benchmark (owner)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-043 | Benchmark defect | none | Unchanged from plan 01; the owner should confirm the expectation (original currency summed across currencies). | none (not tuned) | planned | |

## Exhaustion record (started)

* b-035: plan 02 step 1 comment applied, iteration 2 still fails (comment not followed).
* x-005: plan 02 step 1 comment applied (policy view), iteration 2 still fails.
* x-009: plan 02 step 1 comment applied, iteration 2 still fails.
* A step 9 instruction for these needs one more failed MV iteration (plan 03).

## Totals

23 tuning-split failures: Filter / edge 14 (x-011, x-012, x-015, x-019, x-020, x-021, x-029, x-033, x-032, x-043, x-030, b-035, x-009, x-005), Ambiguity 1 (b-032), Benchmark defect candidate 7 (x-006, x-007, x-010, x-027, x-022, x-042, x-041), Benchmark defect 1 (a-043).
