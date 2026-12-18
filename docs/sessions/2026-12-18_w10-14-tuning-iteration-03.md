# Session 14, wave 10: tuning iteration 3 (MV-first)

Run 929557016731074, branch genie-build-marine_lr_v2 (head 51196e6, checked). Mode: edit. SDK `__version__` 0.1.4 (released wheel). Skill: ontology-tuning (loaded by name; module constants match the skill table).

## Done

* Compared the partial rows x-022, x-041, x-042, x-043 on all rows of the iteration 2 eval before applying plan 03: each differed only in zero-filled claim-detail cells on no-claim rows (x-041 also misses unrequested recoveries columns), so they were covered by the narrowing action.
* Applied plan 03 (ladder step 1 only) in both metric view YAMLs: zero-fill narrowed to claim counts in the Underwriting Year, Client Name and view comments (tie-out difference COALESCE inside the difference only); policy `Outstanding Claim Reserve (USD)` comment reverted to the plan 01 text; policy `Client Party ID` tie-out rule (IS NOT NULL); policy view comment restates NULL severity for nil-claim policies and the array_contains example; top N LIMIT in claim `Client Name` and policy `Written Premium (USD)`; claim `Outstanding Claim Reserve (USD)` hint for case reserves beside the loss ratio.
* `mv_yaml validate` exit 0 (2 files, 0 errors, 0 warnings); `manifest.build_manifest` equals the committed manifest.json (unchanged).
* Deployed ontology-metric-views (dev, 05:40:33Z; source-linked). register_metric_views run 424758970183121 SUCCESS (05:40:47Z-05:42:51Z; smoke 2/2, cardinality 0 failed). New comments confirmed in UC on the policy view.
* Eval run 01f1faa5ee2d1961a18ea6879e289a5c (started 05:43:19Z, DONE, 134 results): tuning 94/105 = 89.5% (+11.4 pp), holdout 24/29 = 82.8% (+0.0 pp, gap 0.0). History entry 3 appended; iterations/03.md written (SDK + triage); asymptote not reached (deltas 0.95, 11.43 pp).
* tuning_plan_03.md marked applied with an outcome on every row. tuning_plan_04.md written from fresh tuning-split triage.
* bundle validate --strict passes for ontology-metric-views and ontology-genie-agents. No agent file changed, so no agent redeploy (the space reads the metric views live). No UC Pages change.

## Findings

* Fixed 16, still failing 7, regressed 4 (a-022, a-046, x-003, x-036).
* Plan 04 has two step 1 actions: x-005 tie-break by Client Name (LIMIT is now followed), a-046 NULL severity rule in the claim view.
* Benchmark issues for the owner: a-043 (defect); unrequested-column candidates x-007, x-009, x-010, x-027, x-036, x-041; convention conflicts x-003 vs x-022/x-041/x-042/x-043 (0 vs NULL for claim-detail amounts with no claims) and a-022 vs b-032 (claim vs policy view for OS by UW year).
* Exhaustion record: b-035 and x-009 closed; x-005 continues (step 1, iteration 4). No agent instruction or example SQL so far.

## Next

Iteration 4 (session 15): run asymptote first; if not reached, apply plan 04 (step 1 only), re-register, eval.
