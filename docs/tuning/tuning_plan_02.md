# Tuning plan 02

From iteration 1 eval run `01f1fa983ae114a8a036f671c8a236a3` (started 2026-12-18T04:05:15Z): tuning 81/105 = 77.1%, holdout 22/29 = 75.9%. Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. 24 tuning failures: 18 carried over from plan 01 and 6 new since baseline (b-035, b-037, x-013, x-018, x-030, x-043).

Holdout fell 3.4 pp while tuning rose 2.9 pp. No agent-layer change was made, so the first action reverts the one MV change with a measured side effect (step 5 Client Party ID COALESCE). Each later iteration must check the holdout gap again.

Evidence: the eval run returns grades without result rows, so triage compares generated with expected SQL. Rows marked *provisional* need both statements re-run side by side before their action is applied. Rows marked *not re-inspected* had no fresh SQL comparison in iteration 1; iteration 2 starts by triaging them.

MV-first: every action is at ladder steps 1-7. There are no step 9-10 actions and no exhaustion records. An agent instruction or example SQL change needs an exhaustion record here first: the MV steps tried, with eval evidence, in at least two iterations.

## mv_marine_cargo_loss_ratio_policy

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| b-037 | Filter / edge | 5 (revert) | Iteration 1 COALESCE of `Client Party ID` to 'Unassigned' makes the expected `Client Party ID IS NULL` match no rows; the agent answered 10 (IS NULL OR 'Unassigned'). Plan 01 b-014 action. Revert the expression to `source.client_party_id` and state in the comment that nil-claim policies have a null id and that per-client answers keep the null group (step 1) for b-014. | b-037 and x-030 pass again; b-014 kept by the comment | planned | |
| x-030 | Join issue | 5 (revert) | The expected SQL filters `Client Party ID IS NOT NULL` on the policy side. After the COALESCE it keeps the Unassigned group, and the agent CASTs the claim-side id to STRING to join. Same revert as b-037. | question answered from the right view and grain | planned | |
| b-035 | Filter / edge | 1 | The agent wrapped severity in `CASE WHEN Claim Count = 0 THEN 0`; the expected measure returns NULL for nil-claim policies. Add to the `Average Claim Severity (USD)` comment: return the measure as is (NULL when there are no claims); do not substitute 0. | question answered from the right view and grain | planned | |
| x-027 | Ambiguity | 1 | The agent now answers from the policy view with `Has Open Claim` and the policy-total reserve. The expected answer takes open claims and their reserve from claim detail (`Claim Status = 'Open'`) beside the policy expiration date. Add to the `Has Open Claim` comment: it filters policies; reserves or counts of the open claims themselves come from mv_marine_cargo_loss_ratio_claim_financials. | question answered from the right view and grain | planned | |
| x-006 (provisional) | Ambiguity | 1 | The agent uses `Has Open Claim = true` (intended route) without the expected `Policy Count` column. It is unconfirmed whether the missing column causes the BAD grade. Re-run both statements; if the values match, report it as a benchmark_defect candidate instead. | question answered from the right view and grain | planned | |
| x-007 (provisional) | Ambiguity | 1 | The agent uses `Has General Average Claim = true` without the expected `General Average Incurred (USD)` column. Same check as x-006. | question answered from the right view and grain | planned | |
| x-009 (provisional) | Filter / edge | 1 | The agent uses `exists(Claim Conveyances, x -> x ILIKE '%Canada to Finland%')` plus `Has Claims` and leaves out `Policy Count`. Add to the `Claim Conveyances` comment: match the exact value with array_contains. Same column check as x-006. | question answered from the right view and grain | planned | |

## mv_marine_cargo_loss_ratio_claim_financials

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-018 (provisional) | Ambiguity | 1 | The agent pivoted open and closed incurred into columns, added shares and premium, and filtered status with ILIKE. The expected answer has one row per `Claim Status` beside the year loss ratio. Add to the `Claim Status` comment: a split by status is one row per status value. | question answered from the right view and grain | planned | |
| x-040 | Join issue | 1 | The agent now uses `Gross Incurred Loss All Conveyances (USD)` and `Conveyance Share of Incurred Loss` (plan 01 synonyms worked), but drives from the policy CTE (`client_lr LEFT JOIN client_conveyance`). The expected answer drives from the claim CTE. Add to the `Conveyance Share of Incurred Loss` comment: rows are client x conveyance from claim detail, with the policy loss ratio attached per client. | question answered from the right view and grain | planned | |

## both views (cross-view combination)

The plan 01 view comments (FULL OUTER JOIN with zero-fill, 2026 has no claims) fixed x-012, x-029, x-031 and x-033, but not the rows below. Next: add the same rule at dimension level (step 1) to the `Underwriting Year` and `Client Name` comments in both views. If these rows still fail in iteration 2, write an exhaustion record before any step 9 agent instruction.

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-043 | Join issue | 1 | The agent's per-view CTEs match the expected views and measures, but the final step is an `INNER JOIN` on `Underwriting Year`, which drops 2026 (policy only). The expected answer uses a FULL OUTER JOIN. | question answered from the right view and grain | planned | |
| x-013 | Filter / edge | 1 | The agent uses a FULL OUTER JOIN but with no `COALESCE(claim, 0)`, and the difference is claim minus policy; the expected answer is policy minus zero-filled claim. Add to the `Underwriting Year` comment: tie-outs are policy total minus claim detail, with claim detail zero-filled. | question answered from the right view and grain | planned | |
| x-036 | Filter / edge | 1 | The agent CROSS JOINs a policy CTE with a claim CTE filtered to underwriting year 2026 (no claim rows) and does not zero-fill. | question answered from the right view and grain | planned | |
| x-001 (not re-inspected) | Join issue | 7 | Plan 01 evidence only. Triage against the iteration 1 SQL first. | question answered from the right view and grain | planned | |
| x-003 (not re-inspected) | Join issue | 7 | Plan 01 evidence only (combined at Policy Number grain). | question answered from the right view and grain | planned | |
| x-004 (not re-inspected) | Join issue | 7 | Plan 01 evidence only (combined on Client Party ID + Client Name). | question answered from the right view and grain | planned | |
| x-005 (not re-inspected) | Join issue | 7 | Plan 01 evidence only. | question answered from the right view and grain | planned | |
| x-022 (not re-inspected) | Join issue | 7 | Plan 01 evidence only (direct join on year; premium repeats per currency). | question answered from the right view and grain | planned | |
| x-025 (not re-inspected) | Ambiguity | 1 | Plan 01 evidence only. | question answered from the right view and grain | planned | |
| x-032 (not re-inspected) | Ambiguity | 1 | Plan 01 evidence only. | question answered from the right view and grain | planned | |
| x-038 (not re-inspected) | Join issue | 7 | Plan 01 evidence only. | question answered from the right view and grain | planned | |
| x-031 (not re-inspected) | Join issue | 7 | Plan 01 evidence only. | question answered from the right view and grain | planned | |
| x-041 (not re-inspected) | Join issue | 7 | Plan 01 evidence only. | question answered from the right view and grain | planned | |
| x-042 (not re-inspected) | Join issue | 7 | Plan 01 evidence only. | question answered from the right view and grain | planned | |

## benchmark (owner)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-043 | Benchmark defect | none | Unchanged from plan 01; the owner should confirm the expectation (original currency summed across currencies). | none (not tuned) | planned | |

## Totals

24 tuning-split failures: Join issue 12, Filter / edge 5, Ambiguity 6, Benchmark defect 1. 4 provisional (x-006, x-007, x-009, x-018); 11 not re-inspected.
