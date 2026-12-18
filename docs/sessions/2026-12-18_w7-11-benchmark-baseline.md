# Session 11 (wave 7): Benchmark Baseline & Tuning Plan 01

Build run 929557016731074, job 622301735375313, task w7_session, continuation 0. Mode edit + allow_execute + allow_deploy. Branch `genie-build-marine_lr_v2` (Git folder checked read-only). SDK `__version__` 0.1.4 from the released wheel. Skill `ontology-tuning` loaded by name. No Git commands, no memory writes.

## What was done
1. Loaded `docs/tuning/benchmark/` (134 questions). `benchmark coverage` exit 0 (cross-view 32.8%, all 8 types, 92/86 per view).
2. `assign_splits` (HOLDOUT_SHARE 0.2): 105 tuning, 29 holdout -> `docs/tuning/splits.json`.
3. Added all 134 questions (`to_space_benchmarks`) to `ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json`. `validate_space`: no problems. `geniespace render agents .rendered --params ../docs/registration/resolved_target.json --check` (in-process, as in sessions 08/09): rc 0, target schema and 2 identifiers resolve, no tokens left.
4. `bundle validate --strict --target dev`: OK for `ontology-genie-agents` and `ontology-metric-views`. `bundle deploy --target dev` (owner authorization 2): updated `genie_spaces.marine_cargo_loss_ratio_agent`, space `01f1fa8cf5da18bc8adb48cb692ec77e`; deployed space shows 134 benchmark questions, update_time 2026-12-18T03:18:57Z.
5. Baseline: `benchmark.run_eval` eval run `01f1fa91d4e51add943fade8660a4bbc`, started 2026-12-18T03:19:27.342078+00:00 (build run started 2026-12-18T02:15:54Z), about 25 min. Overall 101/134 (75.4%); tuning 78/105 (74.3%); holdout 23/29 (79.3%). 133/134 generated SQL, all succeeded; unit_mismatch 0, needs_review 0.
6. Wrote `docs/tuning/accuracy_history.json` (baseline entry), `docs/tuning/iterations/00_baseline.md` (with the quoted scoring definition), `docs/tuning/tuning_plan_01.md`: 27 tuning failures, each with one category and ladder step: Join issue 12, Ambiguity 5, Missing measure 4, Filter / edge 2, Benchmark defect 2, Unit / format 1, Synonym gap 1. `asymptote`: not reached (0 plans applied).

## Notes and limits
* The eval run returns grades only, no result rows. Triage compared generated vs expected SQL. For 10 questions (x-001, x-005, x-012, x-029, x-031, x-033, x-036, x-038, x-041, x-042) the final combine step of the generated SQL was not inspected; they are marked provisional in the plan, and iteration 1 should re-run both statements before applying.
* Data checked for triage: the policy view has a null `Client Party ID` group (explains b-014). Underwriting year 2026 exists only in the policy view.
* Benchmark defects for the owner (suspected): a-043, a-046. Benchmark not edited.
* Conflict: plan 11 task 2 says to add tuning-split benchmarks only; the manifest scope ("add the benchmarks") and the ontology-tuning skill (all questions, so one run scores both splits) win, so all 134 were added. Benchmarks do not feed answers.
* No requests for other sessions. No suppressions.
