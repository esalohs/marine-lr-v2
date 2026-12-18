# Tuning plan 03

**Status: applied** in iteration 3 (session 14, run 929557016731074). YAML validated (`mv_yaml validate` exit 0), ontology-metric-views deployed (dev), register_metric_views run 424758970183121 SUCCESS; eval run `01f1faa5ee2d1961a18ea6879e289a5c` (started 2026-12-18T05:43:19Z): tuning 94/105 = 89.5% (+11.4 pp), holdout 24/29 = 82.8% (+0.0 pp). The narrowing was also applied to the matching zero-fill sentence of each view comment, so the view and dimension comments do not contradict each other. No agent change.

From iteration 2 eval run `01f1fa9eea361bf19efa9b018b2507fc` (started 2026-12-18T04:53:06Z): tuning 82/105 = 78.1%, holdout 24/29 = 82.8%. Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. 23 tuning failures: 13 carried over from plan 02 and 10 regressed in iteration 2.

Evidence: eval result details (generated and expected SQL plus result rows). Every regressed row was compared on all rows. For x-022, x-041, x-042 and x-043 only the first 3 differing rows were inspected; those rows are marked *partial* and the next session must compare all rows before applying their action.

MV-first: every action is at ladder step 1 (comment). b-035, x-005 and x-009 have one iteration where a step 1 comment was not followed. The exhaustion record below starts here; a step 9 agent instruction is allowed only if they still fail after the plan 03 comments (two iterations of MV evidence).

## both views (cross-view combination)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-011, x-012, x-015, x-019, x-020, x-021, x-029, x-033, x-032 | Filter / edge | 1 (narrow) | Plan 02 dimension comments say "COALESCE the claim-detail values to 0". In all rows of each of these, the only difference is a ratio, average, reserve or original-currency value zero-filled on a no-claim row (2026, or a client with no claims) where expected is NULL. Narrow the `Underwriting Year` and `Client Name` comments in both views: zero-fill only claim counts (Claim Count, Open Claim Count) and tie-out differences; leave every other claim-detail value as the measure returns it (NULL). Risk: x-003 and x-004 now pass with zero-filled values; re-check them. | the 9 rows pass; x-001, x-004, x-013, x-031, x-036, x-038 keep passing | applied | All 9 pass. x-001, x-004, x-013, x-031, x-038 keep passing. x-036 now fails on columns only (expected adds unrequested premium); x-003 now fails because its expectation zero-fills 2026 incurred (benchmark convention conflict, see iterations/03.md). |
| x-043 (partial) | Filter / edge | 1 | In the inspected rows, detail GA incurred is zero-filled where expected is NULL; column order also differs. Same narrowing as above. | question answered from the right view and grain | applied | All rows compared first (iteration 2): only zero-filled detail cells differed. Passes in iteration 3. |
| x-022 (partial), x-042 (partial) | Benchmark defect candidate | none | Row counts match. In the inspected rows the values match and only the column order differs. Compare all rows; if only order differs, report to the owner as benchmark_defect. | none (not tuned) | applied | All rows compared: not order only; 2026 detail values were zero-filled where expected is NULL, so both were covered by the narrowing above. Both pass in iteration 3. |

## mv_marine_cargo_loss_ratio_policy

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| b-032 | Ambiguity | 1 (revert) | Regressed. The agent took OS by year from claim detail (5 rows, no 2026); expected uses the policy view (6 rows). Likely cause: the plan 02 comment on policy `Outstanding Claim Reserve (USD)` sending case reserves to claim detail. Revert that comment to the plan 01 text. x-032 then needs its own route; keep the claim-detail hint only in the claim view's `Outstanding Claim Reserve (USD)` comment ("case reserves beside the loss ratio"). | b-032 passes; x-032 keeps the claim-detail route | applied | b-032 and x-032 pass. a-022 (claim view expected for the same OS-by-year question) now fails; its expectation conflicts with b-032 (benchmark_defect candidate). |
| x-030 | Filter / edge | 1 | The one extra row is the NULL `Client Party ID` group (5,000,000 premium, 0 claims); expected excludes it. Add to the `Client Party ID` comment: in reconciliation or tie-outs against claim detail by Client Party ID, filter `Client Party ID` IS NOT NULL on the policy side; keep the null group only in premium-per-client answers (b-014, b-037 keep passing). | x-030 passes; b-014, b-037 keep passing | applied | x-030, b-014, b-037 pass. |
| b-035 | Filter / edge | 1 (exhaustion record) | Plan 02 comment (return NULL, do not substitute 0) not followed: the agent again writes `CASE WHEN Claim Count = 0 THEN 0`. Restate it in the view comment's nil-claim sentence as well. If it still fails in iteration 3: step 9 instruction. | question answered from the right view and grain | applied | b-035 passes; no step 9 needed. |
| x-009 | Filter / edge | 1 (exhaustion record) | Plan 02 array_contains comment not followed (agent uses `array_join(...) ILIKE`). Values match; the `Policy Count` column is missing (benchmark_defect candidate on the column). Put the array_contains example in the view comment too. | question answered from the right view and grain | applied | Route and values now right (exists() on the exact value; premium and LR match). Still graded BAD only for the unrequested Policy Count column: benchmark_defect candidate, no step 9 needed. |
| x-006, x-007, x-010 | Benchmark defect candidate | none | Filters correct and shared values match (x-010 on iteration 2 rows; x-006, x-007 on iteration 1 and 2 single rows). Only a column the question does not name is missing (Policy Count, premium, GA incurred). | none (not tuned) | applied | x-006 passes; x-007, x-010 unchanged (column only, all rows checked): reported to the owner. |
| x-027 | Benchmark defect candidate | none | Route fixed in plan 02; both rows match on policy, expiry and reserve. Only the expected open-claim count column is missing. | none (not tuned) | applied | Unchanged (column only): reported to the owner. |

## mv_marine_cargo_loss_ratio_claim_financials

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-005 | Filter / edge | 1 (exhaustion record) | The plan 02 Client Name comment (LIMIT, not RANK) is in the policy view only; the agent still uses RANK() <= 5 and returns 42 rows (expected 5). Add "top N clients: ORDER BY ... LIMIT N" to the claim view's `Client Name` comment and to the policy `Written Premium (USD)` comment. | question answered from the right view and grain | applied | The agent now uses ORDER BY ... LIMIT 5 (5 rows). Still fails: four clients tie at 2,500,000 and the expected answer breaks ties by client name. Carried to plan 04 (step 1 tie-break). |
| x-041 (partial) | Benchmark defect candidate | none | In the inspected rows the values match; the expected policy and detail recoveries columns are not named in the question. | none (not tuned) | applied | All rows compared (iterations 2 and 3): iteration 2 also zero-filled 2026 (fixed by the narrowing); iteration 3 values match on every shared cell; only the unrequested recoveries columns are missing. benchmark_defect candidate. |

## benchmark (owner)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-043 | Benchmark defect | none | Unchanged from plan 01; the owner should confirm the expectation (original currency summed across currencies). | none (not tuned) | applied | Unchanged; still awaiting the owner. |

## Exhaustion record (started)

* b-035: plan 02 step 1 comment applied, iteration 2 still fails (comment not followed).
* x-005: plan 02 step 1 comment applied (policy view), iteration 2 still fails.
* x-009: plan 02 step 1 comment applied, iteration 2 still fails.
* A step 9 instruction for these needs one more failed MV iteration (plan 03).
* Iteration 3 outcome: b-035 passes (closed). x-009 values right, column-only difference (closed, benchmark_defect candidate). x-005: LIMIT now followed; new tie-break failure, MV step 1 still applicable (plan 04), so no step 9 yet.

## Totals

23 tuning-split failures: Filter / edge 14 (x-011, x-012, x-015, x-019, x-020, x-021, x-029, x-033, x-032, x-043, x-030, b-035, x-009, x-005), Ambiguity 1 (b-032), Benchmark defect candidate 7 (x-006, x-007, x-010, x-027, x-022, x-042, x-041), Benchmark defect 1 (a-043).
