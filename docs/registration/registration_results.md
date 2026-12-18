# Metric View Registration Results (wave 3, session 06)

Build run 929557016731074 (started 2026-12-18T02:15:54Z). Bundle `marine_lr_v2-ontology-metric-views`, target `dev`, deployed from branch `genie-build-marine_lr_v2` at commit d9420b7.

## register_metric_views run

| field | value |
|---|---|
| job id | 822426276895247 (`[dev ethan_lee] register_metric_views`) |
| run id | 15306270253716 |
| result state | SUCCESS (TERMINATED) |
| start time | 2026-12-18T02:19:15Z (after the build run started) |
| end time | 2026-12-18T02:21:19Z |
| target | `${target_catalog}.${target_schema}` (schema created by this deploy) |
| sources | `${source_catalog}.${source_schema}` (DE published tables) |

## Per-view registration

Manifest (`metric_views/manifest.json`, generate_manifest task): 2 entries, 0 warnings. for_each `register_each_mv`: 2 of 2 iterations SUCCESS.

| metric view | registered | columns | yaml |
|---|---|---|---|
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_claim_financials` | yes | 30 | metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml |
| `${target_catalog}.${target_schema}.mv_marine_cargo_loss_ratio_policy` | yes | 23 | metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml |

Both resolve in Unity Catalog as `METRIC_VIEW`. The policy view's materialization `loss_ratio_by_year_client` was created (materialized view present in the target schema).

## Tests

| task | result | detail |
|---|---|---|
| smoke_test | SUCCESS | 2 passed, 0 failed |
| cardinality_test | SUCCESS | 2 checked, 0 failed |

Independent check after the run: `MEASURE(Gross Incurred Loss Ratio (Written Premium))` on the policy view = 0.185544, matching session 05's read-only SQL (0.1855).

## SDK imported

Installed SDK wheel 0.1.4 (not vendored): every task runs in job environment `sdk` whose only dependency is `<sdk_volume_path>/releases/0.1.4/genie_ontology_modeled_knowledge_sdk-0.1.4-py3-none-any.whl`; the bundle contains no vendored SDK package.
