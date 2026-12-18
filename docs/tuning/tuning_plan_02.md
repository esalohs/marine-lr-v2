# Tuning plan 02

**Status: applied** in session 13 (wave 9). MV YAML deployed; register_metric_views run 449994591515118 SUCCESS (04:50:32Z). Iteration 2 eval run `01f1fa9eea361bf19efa9b018b2507fc` (started 2026-12-18T04:53:06Z): tuning 82/105 = 78.1% (+1.0 pp), holdout 24/29 = 82.8% (+6.9 pp). Fixed 11, still failing 13, regressed 10. See docs/tuning/iterations/02.md. Net gain is positive (+1 tuning, +2 holdout), so no action is fully reverted. The zero-fill wording that caused 8 of the regressions is narrowed in plan 03, and the policy `Outstanding Claim Reserve (USD)` redirect (likely cause of b-032) is reverted in plan 03.

From iteration 1 eval run `01f1fa983ae114a8a036f671c8a236a3` (started 2026-12-18T04:05:15Z): tuning 81/105 = 77.1%, holdout 22/29 = 75.9%. Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. 24 tuning failures: 18 carried over from plan 01 and 6 new since baseline (b-035, b-037, x-013, x-018, x-030, x-043).

Holdout fell 3.4 pp while tuning rose 2.9 pp. No agent-layer change was made, so the first action reverts the one MV change with a measured side effect (step 5 Client Party ID COALESCE). Each later iteration must check the holdout gap again.

Evidence: the eval run returns grades without result rows, so triage compares generated with expected SQL. Rows marked *provisional* need both statements re-run side by side before their action is applied. Rows marked *not re-inspected* had no fresh SQL comparison in iteration 1; iteration 2 starts by triaging them.

MV-first: every action is at ladder steps 1-7. There are no step 9-10 actions and no exhaustion records. An agent instruction or example SQL change needs an exhaustion record here first: the MV steps tried, with eval evidence, in at least two iterations.

## mv_marine_cargo_loss_ratio_policy

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| b-037 | Filter / edge | 5 (revert) | Iteration 1 COALESCE of `Client Party ID` to 'Unassigned' makes the expected `Client Party ID IS NULL` match no rows; the agent answered 10 (IS NULL OR 'Unassigned'). Plan 01 b-014 action. Revert the expression to `source.client_party_id` and state in the comment that nil-claim policies have a null id and that per-client answers keep the null group (step 1) for b-014. | b-037 and x-030 pass again; b-014 kept by the comment | applied | b-037 passes; b-014 still passes. x-030 still fails: its one extra row is the NULL Client Party ID group (5,000,000 premium, 0 claims), which the "keep the null group" comment brought in and the expected answer excludes. |
| x-030 | Join issue | 5 (revert) | The expected SQL filters `Client Party ID IS NOT NULL` on the policy side. After the COALESCE it keeps the Unassigned group, and the agent CASTs the claim-side id to STRING to join. Same revert as b-037. | question answered from the right view and grain | planned | |
| b-035 | Filter / edge | 1 | The agent wrapped severity in `CASE WHEN Claim Count = 0 THEN 0`; the expected measure returns NULL for nil-claim policies. Add to the `Average Claim Severity (USD)` comment: return the measure as is (NULL when there are no claims); do not substitute 0. | question answered from the right view and grain | applied | Still fails: the agent again wraps it in `CASE WHEN Claim Count = 0 THEN 0` (0 vs expected NULL). The step 1 comment was not followed. |
| x-027 | Ambiguity | 1 | The agent now answers from the policy view with `Has Open Claim` and the policy-total reserve. The expected answer takes open claims and their reserve from claim detail (`Claim Status = 'Open'`) beside the policy expiration date. Add to the `Has Open Claim` comment: it filters policies; reserves or counts of the open claims themselves come from mv_marine_cargo_loss_ratio_claim_financials. | question answered from the right view and grain | applied | Still fails: the agent now takes the reserve from claim detail with Claim Status (route fixed), and both rows match on policy, expiry and reserve, but the expected open-claim count column is missing. |
| x-006 (provisional) | Ambiguity | 1 | The agent uses `Has Open Claim = true` (intended route) without the expected `Policy Count` column. It is unconfirmed whether the missing column causes the BAD grade. Re-run both statements; if the values match, report it as a benchmark_defect candidate instead. | question answered from the right view and grain | applied (check) | Still fails. Loss ratio matches (0.378676); premium and policy count columns are missing. Reported as a benchmark_defect candidate. |
| x-007 (provisional) | Ambiguity | 1 | The agent uses `Has General Average Claim = true` without the expected `General Average Incurred (USD)` column. Same check as x-006. | question answered from the right view and grain | applied (check) | Still fails. Premium and loss ratio match; the GA incurred column is missing. Reported as a benchmark_defect candidate. |
| x-009 (provisional) | Filter / edge | 1 | The agent uses `exists(Claim Conveyances, x -> x ILIKE '%Canada to Finland%')` plus `Has Claims` and leaves out `Policy Count`. Add to the `Claim Conveyances` comment: match the exact value with array_contains. Same column check as x-006. | question answered from the right view and grain | applied | Still fails. Premium and loss ratio match. The agent now uses `array_join(...) ILIKE` instead of array_contains (the comment was not followed), and leaves out `Policy Count`. Benchmark_defect candidate on the column. |

## mv_marine_cargo_loss_ratio_claim_financials

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-018 (provisional) | Ambiguity | 1 | The agent pivoted open and closed incurred into columns, added shares and premium, and filtered status with ILIKE. The expected answer has one row per `Claim Status` beside the year loss ratio. Add to the `Claim Status` comment: a split by status is one row per status value. | question answered from the right view and grain | applied | Fixed (passes). |
| x-040 | Join issue | 1 | The agent now uses `Gross Incurred Loss All Conveyances (USD)` and `Conveyance Share of Incurred Loss` (plan 01 synonyms worked), but drives from the policy CTE (`client_lr LEFT JOIN client_conveyance`). The expected answer drives from the claim CTE. Add to the `Conveyance Share of Incurred Loss` comment: rows are client x conveyance from claim detail, with the policy loss ratio attached per client. | question answered from the right view and grain | applied | Fixed (passes). |

## both views (cross-view combination)

The plan 01 view comments (FULL OUTER JOIN with zero-fill, 2026 has no claims) fixed x-012, x-029, x-031 and x-033, but not the rows below. Next: add the same rule at dimension level (step 1) to the `Underwriting Year` and `Client Name` comments in both views. If these rows still fail in iteration 2, write an exhaustion record before any step 9 agent instruction.

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-043 | Join issue | 1 | The agent's per-view CTEs match the expected views and measures, but the final step is an `INNER JOIN` on `Underwriting Year`, which drops 2026 (policy only). The expected answer uses a FULL OUTER JOIN. | question answered from the right view and grain | applied | Still fails. In the first 3 differing rows inspected, the agent zero-fills detail GA incurred where expected is NULL (2021, 2022), and orders the columns differently. |
| x-013 | Filter / edge | 1 | The agent uses a FULL OUTER JOIN but with no `COALESCE(claim, 0)`, and the difference is claim minus policy; the expected answer is policy minus zero-filled claim. Add to the `Underwriting Year` comment: tie-outs are policy total minus claim detail, with claim detail zero-filled. | question answered from the right view and grain | applied | Fixed (passes). |
| x-036 | Filter / edge | 1 | The agent CROSS JOINs a policy CTE with a claim CTE filtered to underwriting year 2026 (no claim rows) and does not zero-fill. | question answered from the right view and grain | applied | Fixed (passes). |
| x-001 | Join issue | 1 | Iteration 1 SQL: direct JOIN of both views on year. Covered by the dimension-level FULL OUTER JOIN comments. | question answered from the right view and grain | applied | Fixed (passes). |
| x-003 | Join issue | 1 | Iteration 1 SQL: route premium from policies with route claims, ILIKE on Conveyance. Conveyance comment: exact label, full-year premium. | question answered from the right view and grain | applied | Fixed (passes). |
| x-004 | Filter / edge | 1 | Iteration 1 SQL: FULL OUTER JOIN without zero-fill of open claims. Client Name comment: zero-fill. | question answered from the right view and grain | applied | Fixed (passes). |
| x-005 | Filter / edge | 1 | Iteration 1 SQL: RANK() <= 5 returns extra rows. Client Name comment: ORDER BY ... LIMIT N, not RANK. | question answered from the right view and grain | applied | Still fails: the agent still uses RANK() <= 5 and returns 42 rows (expected 5); the comment was not followed. |
| x-022 | Join issue | 1 | Iteration 1 SQL: LEFT JOIN from the claim CTE. Covered by the Underwriting Year comment. | question answered from the right view and grain | applied | Still fails: 16 rows both. In the first 3 differing rows inspected, values match but the premium and reserve columns are in swapped order. |
| x-025 | Ambiguity | 1 | Iteration 1 SQL: incurred from claim detail, no claim count. FX Rate Date comment: claim count per date plus policy totals. | question answered from the right view and grain | applied | Fixed (passes). |
| x-032 | Ambiguity | 1 | Iteration 1 SQL: case reserves from the policy view. Policy `Outstanding Claim Reserve (USD)` comment redirects to claim detail. | question answered from the right view and grain | applied | Still fails: route now matches, but the only differing row is 2026 (reserve zero-filled to 0, expected NULL). The redirect comment likely caused the b-032 regression. |
| x-038 | Join issue | 1 | Iteration 1 SQL: INNER JOIN of per-view CTEs. Covered by the Underwriting Year comment. | question answered from the right view and grain | applied | Fixed (passes). |
| x-031 | Join issue | 1 | Iteration 1 SQL: direct JOIN of both views. Covered by the Underwriting Year comment. | question answered from the right view and grain | applied | Fixed (passes). |
| x-041 | Ambiguity | 1 | Iteration 1 SQL: `Currency Code` ILIKE '%USD%', no recoveries. Currency Code comment: exact code. | question answered from the right view and grain | applied | Still fails. In the first 3 differing rows inspected, the values shown match, but the expected policy and detail recoveries columns (not named in the question) are missing. Benchmark_defect candidate. |
| x-042 | Join issue | 1 | Iteration 1 SQL: direct JOIN of both views. Covered by the Underwriting Year comment. | question answered from the right view and grain | applied | Still fails: the join is fixed (6 rows). In the first 3 differing rows inspected, the values match but the column order differs (policy paid, policy OS, detail paid, detail OS vs paid pair then OS pair). |

## benchmark (owner)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-043 | Benchmark defect | none | Unchanged from plan 01; the owner should confirm the expectation (original currency summed across currencies). | none (not tuned) | not tuned | Still fails, as expected. Owner request stands. |

## Totals

24 tuning-split failures: Join issue 12, Filter / edge 5, Ambiguity 6, Benchmark defect 1. 4 provisional (x-006, x-007, x-009, x-018); 11 not re-inspected.
