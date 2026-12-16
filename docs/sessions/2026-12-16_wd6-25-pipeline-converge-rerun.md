# Session 25 (wave d6), rerun: Deploy and run the pipeline, fix until stable

Job run 247035117893071, mode converge, continuation 0. Branch `genie-build-marine_lr_v2` confirmed (Git folder HEAD 2192083). No Git commands run. Earlier run of this session: 840386869272664 (`blocked` on the failed-records budget; see `2026-12-16_wd6-25-pipeline-converge.md`).

## Context

* Branch sync before this wave pulled commit 2192083 ("de_pipeline budget: 4 designed drops + 1 warning"): `runtime_targets.de_pipeline.stability` is now `max_failed_records: 5`, `max_dropped_records: 4`. This resolves the earlier request to the owner.
* `data-pipelines/RUN_NOTES.md` was inherited uncommitted from run 840386869272664.

## Attempt 1 (stable)

* `bundle deploy --target dev`: 0 created, 0 changed, 1 unchanged.
* `bundle run de_pipeline --target dev`: update `030c6c70-6ac7-4d92-9e87-8c4b3b39c5e3` on pipeline `1d6167b7-ffa5-4a1b-bdd0-2af2da3553da`, 14:56:40-14:58:38 UTC, **COMPLETED**. All 16 flows completed, no ERROR or WARN events.
* Data quality: 0 failed, 0 dropped (budget 5 / 4). Source data was unchanged, so 8 validated flows were planned `NO_OP` (no data_quality reported); quarantine and downstream flows were recomputed. Results of the last full evaluation (update ee45a6a1: 4 drops on `claim_in_published_model`, 1 warning on `one_location_per_claim`, both designed) are recorded in RUN_NOTES.md and stay within the new budget too.
* Tables: all 16 materialized views (6 transform, 6 transform quarantine, 4 published) have `last_refreshed_at` between 14:58:05 and 14:58:36 UTC, after build start 14:53:12 UTC. Row counts: policy 219, client 48, eclipse_claim_attributes 223, claim 223, fx_rate 7578, claim_financial 224, dim_policy 219, dim_client 48, fact_claim_financial 224, fact_policy_loss_ratio 219; quarantines 0 except eclipse_claim_attributes_quarantine 4.
* Designed columns (`docs/design/pipeline_design.md`): every listed column exists in its table (the only unmatched names were the Gate 1 decision ids `underwriting_year_rule`, `conveyance_source`, `general_average_rule`, not columns).
* Self-soak not applicable (pipeline, `soak_minutes: 0`).

## Changes

* `data-pipelines/RUN_NOTES.md`: final update 030c6c70, refresh times, NO_OP note, budget resolved, attempt 2 entry. No pipeline code changes; no expectation changed.

## Checks

* Latest update started during this run COMPLETED: pass.
* Designed tables > 0 rows and refreshed during this run (quarantine excepted): pass.
* Designed columns present: pass.
* Expectation budget (failed <= 5, dropped <= 4): pass (0 / 0).
* `bundle validate --strict --target dev` (data-pipelines): Validation OK.

## Notes for later sessions

* Session 26 / Gate 2: reconcile the 4 Eclipse claims in `eclipse_claim_attributes_quarantine` and the 1 claim with two location labels.
* The gate reads data quality for the latest update only; with unchanged sources it will see 0/0 because of NO_OP planning.
