# Run notes: marine_lr_v2_pipeline (dev)

Session 25 (wave d6). First written in build job run 840386869272664; updated in build job run 247035117893071 (started 2026-12-16 14:53:12 UTC).

* Pipeline `[dev ethan_lee] marine_lr_v2_pipeline`, id `1d6167b7-ffa5-4a1b-bdd0-2af2da3553da` (created by `bundle deploy --target dev` in run 840386869272664; unchanged by the deploy in run 247035117893071).
* Final update `030c6c70-6ac7-4d92-9e87-8c4b3b39c5e3` (run 247035117893071): started 2026-12-16 14:56:40 UTC (API_CALL), **COMPLETED** 14:58:38 UTC. No ERROR or WARN events.
* Previous update `ee45a6a1-bfe2-4cf6-8a56-9be92bf5fa7a` (run 840386869272664): COMPLETED 13:50:18 UTC; first full computation, source of the expectation metrics below.

## Rows per table (all materialized views, refreshed by update 030c6c70)

Refresh times below are from update ee45a6a1. Update 030c6c70 refreshed all 16 between 14:58:05 and 14:58:36 UTC (`last_refreshed_at`), with the same row counts.

| table | rows | last refreshed (UTC) |
|---|---|---|
| transform.policy | 219 | 13:49:59 |
| transform.client | 48 | 13:49:59 |
| transform.eclipse_claim_attributes | 223 | 13:49:59 |
| transform.claim | 223 | 13:50:04 |
| transform.fx_rate | 7578 | 13:49:59 |
| transform.claim_financial | 224 | 13:50:10 |
| transform.policy_quarantine | 0 | 13:49:59 |
| transform.client_quarantine | 0 | 13:49:56 |
| transform.eclipse_claim_attributes_quarantine | 4 | 13:49:59 |
| transform.claim_quarantine | 0 | 13:50:07 |
| transform.fx_rate_quarantine | 0 | 13:49:59 |
| transform.claim_financial_quarantine | 0 | 13:50:11 |
| published.dim_policy | 219 | 13:50:14 |
| published.dim_client | 48 | 13:50:03 |
| published.fact_claim_financial | 224 | 13:50:14 |
| published.fact_policy_loss_ratio | 219 | 13:50:17 |

transform = `crb_we_marine_uat.dev_ethan_lee_transform_v2`, published = `crb_we_marine_uat.dev_ethan_lee_published_v2`. Counts match the session 24 logic check.

## Expectations (update ee45a6a1, flow_progress data_quality)

Update 030c6c70: source data was unchanged, so the planner chose `NO_OP` for the 8 validated tables (policy, client, eclipse_claim_attributes, claim, fx_rate, claim_financial, dim_client, fact_claim_financial) and complete recompute for the rest. NO_OP flows do not report data_quality, so this update reports 0 failed and 0 dropped records. The expectation results of the last full evaluation (ee45a6a1) are below; `eclipse_claim_attributes_quarantine` still holds the 4 dropped claims.

Every expectation passed with 0 failed records except:

| dataset | expectation | action | failed | dropped |
|---|---|---|---|---|
| eclipse_claim_attributes_validated | claim_in_published_model | drop | 4 | 4 |
| eclipse_claim_attributes_validated | one_location_per_claim | warn | 1 | 0 |

Totals: failed 5, dropped 4, warned 1. Both are designed outcomes: the 4 drops are the Gate 1 decision `eclipse_unmatched_claims`, and the 1 warning is the known claim with two location labels (pipeline_design.md). No expectation was changed.

**Budget (resolved):** in run 840386869272664 the budget was `max_failed_records: 0`, which the designed 5 failed records could not meet. The owner set `max_failed_records: 5` and `max_dropped_records: 4` (commit 2192083). Both updates are within it: ee45a6a1 5 failed / 4 dropped, 030c6c70 0 / 0. No expectation was changed. Session 26 / Gate 2 should reconcile the 4 dropped Eclipse claims and the 1 warning.

## Attempts

1. Run 840386869272664: deploy (pipeline created) + run: update ee45a6a1 COMPLETED, all 16 tables populated. Classified `unhealthy` only because of the failed-records budget above. No code change.
2. Run 247035117893071, attempt 1: deploy (0 changed) + run: update 030c6c70 COMPLETED, all 16 tables refreshed during this run, 0 failed / 0 dropped (budget 5 / 4). Classified `stable`. No code change.
