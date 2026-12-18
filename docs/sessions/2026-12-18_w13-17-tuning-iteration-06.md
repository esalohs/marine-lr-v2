# Session 17 (wave 13): Tuning iteration 6 (conditional, MV-first) and tuning summary

Run 929557016731074, branch genie-build-marine_lr_v2 (head 25b646d, checked via the Repos API). Mode: edit (allow_execute, allow_deploy). SDK 0.1.4 (released wheel from the sdk_wheels volume). Skill: ontology-tuning (loaded by name; module constants match the skill table).

## Stop rule check (before work)

`benchmark.asymptote` over 6 entries: reached=false (5 plans; last deltas -1.90, 2.86 pp; holdout gap 3.45 pp). Full iteration run.

## Change (plan 06)

* Ladder step 1, mv_marine_cargo_loss_ratio_claim_financials, `Client Party ID` comment: never null in this view; to check unassigned (nil-claim) policies, filter `Policy Number` IN the policy-view numbers where `Client Party ID` IS NULL (x-037). Checked first: fact_claim_financial has 0 null client_party_id in 224 rows.
* All other plan 06 rows are benchmark defect candidates (not tuned). No agent, glossary or Pages change.

## Deploy and register

* mv_yaml validate: exit 0, 2 files, 0 errors, 0 warnings. manifest.build_manifest output identical to the committed manifest.json (not rewritten).
* `bundle deploy --target dev` (ontology-metric-views): 0 created, 0 changed, 3 unchanged (source-linked).
* register_metric_views job 822426276895247, run 120943572987168: TERMINATED SUCCESS (generate_manifest, smoke_test 2/2, cardinality_test 2/2). SHOW CREATE TABLE on the claim view shows the new comment.
* No agents redeploy (no agent file changed).

## Evaluation

Genie eval run 01f1fab7b30419c891eb798cfcad7c99, space 01f1fa8cf5da18bc8adb48cb692ec77e, started 2026-12-18T07:50:31.250952+00:00 (134 questions, splits identical to splits.json):
* Tuning 92/105 = 87.6% (-2.9 pp), holdout 24/29 = 82.8% (+3.4 pp, its best).
* Fixed x-010, x-032, x-037 (plan action). Regressed a-018, a-022, a-043, b-014, b-032, x-018 (none use the changed dimension; variation). Triage in iterations/06.md.
* `asymptote` after appending: {"reached": false, "reason": "tuning accuracy still improving: last 2 deltas [2.8572, -2.8572] pp (each must be < 1.0); 6 tuning plans applied without reaching the asymptote", "fix_iterations": 6, "last_deltas_pp": [2.8572, -2.8572], "holdout_gap_pp": 0.0, "exhausted": true}

## Files

* ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml
* docs/tuning/accuracy_history.json (entry 6), docs/tuning/iterations/06.md, docs/tuning/tuning_plan_06.md (outcomes), docs/tuning/tuning_summary.md (new). No tuning_plan_07 (N = 6).

## Checks

* iteration_06: pass. asymptote: FAIL (not reached, exhausted; docs/tuning/owner_acceptance.md does not exist). tuning_summary: pass. mv_first: pass (0 instructions, 0 example SQL; agent file last modified 03:18Z, before the baseline). bundle validate --strict dev: OK for both bundles.

## Notes

* Holdout blindness slip: while inspecting the Result object shape, one result was printed and it was a holdout question (a-029: text and generated SQL). It was not triaged or used for any change.

## Requests

* Owner: accept the curve by committing docs/tuning/owner_acceptance.md (date, the asymptote output above, why) or append iterations; decide the open benchmark conventions (x-003 0 vs NULL; a-022 vs b-032 view for outstanding reserve; unrequested-column questions x-006, x-007, x-009, x-010, x-027, x-036, x-041, b-014).
