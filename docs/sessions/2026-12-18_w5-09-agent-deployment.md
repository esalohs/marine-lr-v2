# Session 09 (wave 5): Genie Agent Deployment & Probe

Build run 929557016731074, branch `genie-build-marine_lr_v2` (verified on the Git folder, read-only). SDK 0.1.4 wheel from the sdk_wheels volume. Mode edit + allow_execute + allow_deploy. No Git commands, no agent file edits.

## What was done
1. Rendered `agents/` to `.rendered/` with `geniespace.main(['render', ...,'--params','../docs/registration/resolved_target.json','--check'])` in-process (same workaround as session 08: the CLI subprocess fails auth on serverless). rc 0, schema and 2 identifiers resolve.
2. `bundle validate --strict --target dev` from `ontology-genie-agents/`: Validation OK. Overrides file present (not read for values, not edited).
3. `bundle deploy --target dev` (owner authorization 2): created `genie_spaces.marine_cargo_loss_ratio_agent`.
4. `bundle summary`: space id `01f1fa8cf5da18bc8adb48cb692ec77e` (one genie_spaces resource).
5. Probe with the first sample question: COMPLETED, query attachment SUCCEEDED (SQL on `mv_marine_cargo_loss_ratio_policy` with the gross incurred loss ratio measure by underwriting year).
6. Wrote `docs/deployment/deployment_results.md`.

## Checks
| check | result |
|---|---|
| render --check | pass |
| bundle validate --strict --target dev | pass |
| bundle deploy --target dev | pass |
| agent_probe | pass (1/1) |

## Notes
* Deployed space is source-linked (dev mode) and lives under `/Workspace/Users/ethan.lee@databricks.com/.bundle/marine_lr_v2-ontology-genie-agents/dev/genie`. Permissions: none beyond the deploying developer (dev default).
* No requests for other sessions.
