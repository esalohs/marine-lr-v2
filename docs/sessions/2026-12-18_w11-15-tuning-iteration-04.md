# Session 15, wave 11: tuning iteration 4 (conditional, MV-first)

Run 929557016731074, branch genie-build-marine_lr_v2 (head 6f88d60, checked via the Repos API). Mode: edit (allow_execute, allow_deploy). SDK `__version__` 0.1.4 (released wheel, installed with `python -m pip`). Skill: ontology-tuning (loaded by name; module constants match the skill table).

## Done

* `benchmark.asymptote` before the work: not reached (3 plans; deltas 0.95, 11.43 pp; holdout gap 0.0), so iteration 4 ran.
* Applied plan 04 (ladder step 1 only): top N tie-break by `Client Name` ascending in policy `Written Premium (USD)` and `Client Name` and claim `Client Name` comments; NULL rule (never COALESCE to 0) in claim `Average Claim Severity (USD)` comment.
* `mv_yaml validate` exit 0 (2 files, 0 errors, 0 warnings); manifest.json unchanged (build_manifest equal).
* Deployed ontology-metric-views dev (1 changed: jobs.register_metric_views; source-linked). register_metric_views run 964547202694666 TERMINATED SUCCESS (06:24:38-06:26:41; smoke 2/2, cardinality 0 failed). New comments confirmed in UC.
* Eval run 01f1faac0d841024a4404e61fc0adc31 (started 06:27:09Z, 134 results): tuning 92/105 = 87.6% (-1.9 pp), holdout 23/29 = 79.3% (-3.4 pp). Result ids are Genie benchmark ids; mapped to question ids with `benchmark.benchmark_id` (134/134 mapped) before scoring. History entry 4 appended; iterations/04.md written; asymptote not reached (deltas 11.43, -1.90 pp; holdout gap 3.45 pp).
* `write_iteration_md` lists failures by `Result.split`, which the eval leaves empty, so results were tagged from `assign_splits` before writing (tuning ids only listed; checked 13 ids, all tuning).
* tuning_plan_04.md outcomes recorded; tuning_plan_05.md written from fresh tuning-split triage (one step 1 action: policy-view severity NULL rule for b-035).
* bundle validate --strict passes for ontology-metric-views and ontology-genie-agents. No agent file changed, so no agent redeploy. No UC Pages change.

## Findings

* Fixed 4 (x-005, a-046 by the plan; a-022, a-043 by run-to-run variation), regressed 6 (b-032, b-035, x-006, x-032, x-039, x-040), still failing 7.
* Only b-035 is tunable (missing NULL rule on the policy view). The rest are benchmark convention conflicts or unrequested-column candidates, or variation across runs.
* Holdout gap 3.45 pp exceeds the 2.0 pp tolerance; there are no agent-layer changes to revert.
* Owner requests (carried over, extended): decide the 0 vs NULL convention (x-003, x-039 vs x-022/x-041/x-042/x-043), the claim vs policy view for OS by UW year (a-022, b-032, x-032), and the unrequested-column candidates (x-006, x-007, x-009, x-010, x-027, x-036, x-040, x-041); a-043 defect.

## Next

Iteration 5 (if scheduled): run asymptote first; if not reached, apply plan 05.
