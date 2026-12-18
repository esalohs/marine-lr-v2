# Session 12 (wave 8): Tuning Iteration 1 (MV-First)

Build run 929557016731074, job 622301735375313, task w8_session, continuation 0. Mode edit + allow_execute + allow_deploy. Branch `genie-build-marine_lr_v2` at 8d7e9af (checked read-only via the Repos API). SDK `__version__` 0.1.4 from the released wheel. The UC skill could not be loaded, so the workspace SKILL.md was followed. No Git commands, no memory writes.

## Result: PASS
Tuning 78/105 (74.3%) -> 81/105 (77.1%), +2.9 pp. Holdout 23/29 (79.3%) -> 22/29 (75.9%), -3.4 pp. The asymptote is not reached (1 of the 3 plans the stop rule needs).

## Problems and root causes (from tuning_plan_01)
* The policy view had no attributes for claim conditions, so agents built cross-view joins. Fix (step 6): the source is now a SQL query that LEFT JOINs a per-policy aggregate of fact_claim_financial (219 rows kept; flag counts 2/1/108/109 match the expected-SQL subqueries). It adds the dimensions Has Open Claim, Has General Average Claim and Claim Conveyances.
* Same-named measures appear in both views and there was no cross-view combine rule. Fix (step 1): comments on both views and on the severity and recoveries measures, describing a per-view FULL OUTER JOIN with zero-fill (2026 has no claims).
* x-015 reserve share: new measure Outstanding Share of Incurred Loss (fraction, percentage format). x-040: synonyms on Gross Incurred Loss All Conveyances (USD).
* b-014: Client Party ID was COALESCEd to 'Unassigned' (step 5). This fixed b-014 but broke b-037, and probably x-030. tuning_plan_02 reverts it.

## What ran
1. `mv_yaml validate`: first run raised MV003 (`f.*` in the source SQL). The columns are now listed explicitly, and the rerun exits 0 (2 files, 0 errors). `manifest.build_manifest` gave the same 2 entries, so manifest.json is unchanged.
2. `bundle validate --strict` and `bundle deploy --target dev` for ontology-metric-views (source-linked; 3 resources unchanged).
3. `bundle run register_metric_views --target dev`: run 246440779499640, SUCCESS, 04:02:17Z-04:04:21Z. Smoke tests: 2 passed. Cardinality tests: 2 checked, 0 failed. Independent check: the headline loss ratio is still 0.185544, and the new dimensions return the expected policy counts.
4. `benchmark.run_eval` on space 01f1fa8cf5da18bc8adb48cb692ec77e: eval run 01f1fa983ae114a8a036f671c8a236a3, started 2026-12-18T04:05:15Z (after the build start at 02:15:54Z), about 26 minutes. The results come back with Genie benchmark ids, so they were mapped to question ids by exact question text (134/134 matched, none ambiguous) before `score`.
5. Results were written to accuracy_history.json (entry 1), iterations/01.md (via write_iteration_md; checked that it contains no holdout ids), tuning_plan_01.md (marked applied, with an outcome for all 27 rows) and tuning_plan_02.md (24 tuning failures; the row set matches the eval failure list exactly).
6. `bundle validate --strict --target dev` passed for both ontology-metric-views and ontology-genie-agents.

## Decisions
* No agent-layer changes (steps 9-10) and no agent redeploy, because the space reads the metric views live. No Pages changes.
* Step 7 cross-view actions were applied as step 1 comments, not as structural joins.
* Holdout fell while tuning rose. With no agent change to revert, plan 02 starts by reverting the MV change that had a measured side effect.
* The `%pip install` magic failed on pip constraints, so the same released wheel was installed with `python -m pip`.

## Files
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml
* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml
* docs/tuning/accuracy_history.json, docs/tuning/iterations/01.md, docs/tuning/tuning_plan_01.md, docs/tuning/tuning_plan_02.md

## Assets
* Metric views crb_we_marine_uat.dev_ethan_lee_semantic_v2.mv_marine_cargo_loss_ratio_policy and mv_marine_cargo_loss_ratio_claim_financials, re-registered by job 822426276895247 run 246440779499640.

## Requests
* Owner: benchmark defects a-043 (still fails) and a-046 (passes now with no targeted change, which suggests a grading issue). The benchmark was not edited.
