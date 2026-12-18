# Session 06 (wave 3, rerun): Metric View Registration & Smoke Tests

Job run 929557016731074, mode edit (allow_deploy, allow_execute), continuation 0. Branch `genie-build-marine_lr_v2` at d9420b7 (checked read-only via the Repos API). No Git commands. No memory writes.

## Result: PASS

## Background
The previous run (594171174737290) was blocked: the bundle schema defaulted to `published_v2`, colliding with the DE published schema `dev_ethan_lee_published_v2`. The owner fixed it before this run: commit d9420b7 "set target schema" sets `sdk_config.json` `target_schema` to `semantic_v2`, and the overrides file now resolves `schema_name` = `semantic_v2` (seen via `bundle summary`; overrides file not read or printed). Resolved ontology schema `crb_we_marine_uat.dev_ethan_lee_semantic_v2` did not exist before deploy (information_schema check), so no collision.

## What ran
1. `bundle validate --strict --target dev` (ontology-metric-views): Validation OK.
2. `bundle deploy --target dev`: created `schemas.ontology_schema` (dev_ethan_lee_semantic_v2), its grants, and `jobs.register_metric_views` (job 822426276895247). Source-linked deployment.
3. `bundle run register_metric_views --target dev`: run 15306270253716, SUCCESS, 02:19:15Z-02:21:19Z (build run started 02:15:54Z).
   * generate_manifest: 2 views, 0 warnings.
   * register_each_mv: 2/2 iterations SUCCESS, both `status: registered` (claim_financials 30 columns, policy 23 columns).
   * smoke_test: 2 passed, 0 failed. cardinality_test: 2 checked, 0 failed.
4. Independent verification: both views listed as METRIC_VIEW in information_schema; materialization `loss_ratio_by_year_client` created; policy view headline loss ratio 0.185544 = session 05's 0.1855.
5. SDK: deployed job environment `sdk` installs the 0.1.4 wheel from `<sdk_volume_path>/releases/0.1.4/`; no vendored copy in the bundle.

## Files
* `docs/registration/registration_results.md` (new)
* `docs/registration/resolved_target.json` (new): catalog crb_we_marine_uat, schema dev_ethan_lee_semantic_v2, warehouse_id 5515d771ccfdc65c (from bundle summary).

## Assets
* Schema `crb_we_marine_uat.dev_ethan_lee_semantic_v2` (bundle-managed) with 2 metric views and 1 materialization.
* Job 822426276895247 `[dev ethan_lee] register_metric_views`.

## Checks
| check | result |
|---|---|
| branch | pass |
| bundle validate --strict (dev) | pass |
| bundle deploy (dev) | pass |
| registration_job | pass |
| mv_smoke | pass |
| resolved_target | pass |

## Requests
None. Note for later sessions: the target schema is now `semantic_v2` (dev: `dev_ethan_lee_semantic_v2`); render agents with `docs/registration/resolved_target.json`.
