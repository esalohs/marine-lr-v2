# Tuning plan 01

From baseline eval run `01f1fa91d4e51add943fade8660a4bbc` (tuning 78/105 = 74.3%, holdout 23/29 = 79.3%). Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. Every action is `planned`; iteration 1 applies them, MV-first. No agent-layer (step 9-10) actions: no exhaustion records exist yet.

Evidence: the evaluation run returns GOOD/BAD grades without result rows, so triage compares generated SQL with expected SQL. Rows marked *provisional* had the final combine step of the generated SQL cut off in triage; iteration 1 should re-run both statements side by side before applying their action.

## mv_marine_cargo_loss_ratio_policy

Step 6: add policy-grain boolean dimensions derived from the claim table (has open claim, has general average claim) and a claim-conveyance attribute (for example an array or flag per conveyance) so claim-condition filters on policies need no cross-view join. Step 5: COALESCE nullable `Client Party ID` to an explicit Unknown label so a NOT NULL filter does not drop the group.

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| b-014 | Filter / edge | 5 | Generated SQL equals expected except `WHERE Client Party ID IS NOT NULL`; the policy view has 1 null `Client Party ID` group (checked), which the filter drops. | question answered from the right view and grain | planned | |
| x-006 | Missing measure | 6 | Policy view has no 'has an open claim' attribute; agent filtered claims with `ILIKE '%open%'` and rebuilt the ratio per policy. | question answered from the right view and grain | planned | |
| x-007 | Missing measure | 6 | Policy view has no 'has a general average claim' attribute; agent used `HAVING General Average Incurred > 0` and rebuilt the ratio with try_divide. | question answered from the right view and grain | planned | |
| x-009 | Missing measure | 6 | Policy view has no claim-conveyance attribute; agent joined the claim view on Policy Number with ILIKE. | question answered from the right view and grain | planned | |
| x-010 | Missing measure | 6 | Same as x-009; agent also returned one row per policy instead of a total. | question answered from the right view and grain | planned | |

## mv_marine_cargo_loss_ratio_claim_financials

Step 1: view and measure comments on `Average Claim Severity (USD)` and `Recoveries (USD)` saying claim-level questions use this view; the policy view copies are policy totals.

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-032 | Ambiguity | 1 | Agent used the policy view for `Average Claim Severity (USD)`; the claim-detail view is expected. | question answered from the right view and grain | planned | |
| a-044 | Ambiguity | 1 | Agent used the policy view for `Recoveries (USD)`; the claim-detail view is expected. | question answered from the right view and grain | planned | |

## both views (cross-view combination)

Step 1: comments on both views and on same-named measures (paid, outstanding, net incurred, severity, recoveries) separating policy totals from claim detail (x-025, x-027, x-032). Step 7: per `docs/data_profiles/data_model_summary.md` cardinality, document that the views combine per view on shared dimensions (underwriting year, client name) with zero-fill for years with no claims (2026), never a direct join; consider moving claim-detail measures needed beside premium onto the policy view at policy grain. Step 4: format the reserve share as a ratio (x-015). Step 2: synonyms for the all-conveyances incurred measure (x-040). Step 5: zero/empty handling for years with no claims (x-036).

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-001 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-003 | Join issue | 7 | Agent combined at `Policy Number` grain with ILIKE instead of per year per view. | question answered from the right view and grain | planned | |
| x-004 | Join issue | 7 | Agent combined on `Client Party ID` + `Client Name`; expected combines on `Client Name` only. | question answered from the right view and grain | planned | |
| x-005 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-012 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-015 | Unit / format | 4 | Agent multiplied the reserve share by 100 (percentage vs ratio) and read reserves from the policy view. | question answered from the right view and grain | planned | |
| x-022 | Join issue | 7 | Agent joined the two views directly on `Underwriting Year` (premium repeats per currency row). | question answered from the right view and grain | planned | |
| x-025 | Ambiguity | 1 | Agent took incurred from claim detail by FX date; expected takes premium and incurred from policy totals plus claim count by FX date. | question answered from the right view and grain | planned | |
| x-027 | Ambiguity | 1 | Agent answered at claim grain (`Broker Claim Number`); expected is per policy (open claims, reserve, expiration date). | question answered from the right view and grain | planned | |
| x-029 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-031 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-032 | Ambiguity | 1 | Agent answered case reserves from the policy view alone; expected combines policy LR with claim-detail reserves. | question answered from the right view and grain | planned | |
| x-033 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-036 (provisional) | Filter / edge | 5 | Claim detail has no 2026 rows (checked); expected handles the empty claim side. Combine step not inspected (SQL truncated in triage). | question answered from the right view and grain | planned | |
| x-038 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-040 | Synonym gap | 2 | Agent used `Gross Incurred Loss (USD)` where expected uses the all-conveyances incurred measure next to `Conveyance Share of Incurred Loss`. | question answered from the right view and grain | planned | |
| x-041 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |
| x-042 (provisional) | Join issue | 7 | Per-view CTEs use the expected views and measures as far as inspected (x-005 ranks with RANK() instead of LIMIT 5); the final combine step was not inspected (SQL truncated in triage). Expected uses FULL OUTER JOIN with zero-fill; underwriting year 2026 exists in the policy view only (policy 2021-2026, claim detail 2021-2025, checked). | question answered from the right view and grain | planned | |

## benchmark (owner)

None: reported as `benchmark_defect` for the owner; not tuned for.

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-043 | Benchmark defect | none | Agent answered in text that the original-currency measure is null unless one currency is selected; expected SQL sums across currencies. Owner to confirm the expectation. | question answered from the right view and grain | planned | |
| a-046 | Benchmark defect | none | Generated SQL uses the same view, measure and filters as expected, only wrapped in a subquery grouped by the single filtered currency. Suspected grading issue; owner to confirm. | question answered from the right view and grain | planned | |

## Totals

27 tuning-split failures classified: Ambiguity 5, Benchmark defect 2, Filter / edge 2, Join issue 12, Missing measure 4, Synonym gap 1, Unit / format 1.
