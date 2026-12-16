# Session 25 (wave d6): Deploy and run the pipeline, fix until stable

Job run 840386869272664, mode converge, continuation 0. Branch `genie-build-marine_lr_v2` confirmed (git HEAD). No Git commands run.

## What happened

* Attempt 1: `bundle deploy --target dev` in `data-pipelines/` created `pipelines.de_pipeline` = `[dev ethan_lee] marine_lr_v2_pipeline` (id `1d6167b7-ffa5-4a1b-bdd0-2af2da3553da`). `bundle run de_pipeline --target dev` -> update `ee45a6a1-bfe2-4cf6-8a56-9be92bf5fa7a` COMPLETED (13:48:31-13:50:18 UTC), no ERROR/WARN events, all 16 flows completed.
* Every designed table in transform and published has rows and was refreshed by this update (see `data-pipelines/RUN_NOTES.md`); only eclipse_claim_attributes_quarantine (4) is non-empty among quarantines. Row counts equal the session 24 logic check.
* Expectations: failed records only on `claim_in_published_model` (drop, 4; Gate 1 `eclipse_unmatched_claims`) and `one_location_per_claim` (warn, 1; known in the design). Totals failed 5 / dropped 4 / warned 1.

## Problem / root cause

The runtime target budget `stability.max_failed_records: 0` (waves.json) conflicts with the Gate 1 design. The wave gate (`wave_gate_check` `_pipeline_data_quality`) adds up `failed_records` from every expectation, warn and drop included, so the designed outcomes count as 5 > 0. The pipeline is correct for the design; the cause is outside `owned_paths` (manifest is read-only). Weakening or removing the expectations or turning them into silent filters to get under the budget would hide the designed data-quality signal and break guardrail 13 and plan 25, so I stopped after attempt 1 as `blocked`. Rerunning would give the same result.

## Changes

* `data-pipelines/RUN_NOTES.md` (new): final update, rows per table, expectation metrics, attempts, budget conflict.
* No pipeline code changes.

## Checks

* Latest update since build start COMPLETED: pass.
* 16 designed tables (incl. 6 quarantine) have rows / last refresh in this run (after build run start 13:20:54 UTC): pass.
* Failed-records budget (max 0): fail (5). I recomputed it from the pipeline's event log table with the gate's summing logic. The pipeline has no `event_log` spec, so the gate itself reads the events API for the same events (assumed same totals).
* `bundle validate --strict --target dev`: Validation OK.
* Designed column lists not re-checked column by column (the integrator checks the gate criteria).

## Requests

* owner: in `docs/plans/waves.json` runtime target `de_pipeline`, set `stability.max_failed_records` to at least 5 (or replace it with `max_dropped_records: 4`, which still lets warnings through) so the budget matches the Gate 1 design, then rerun wave d6. Session 26 / Gate 2 should reconcile the 4 dropped claims and the 1 warning.
