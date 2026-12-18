# Genie Agent Deployment Results

Build run 929557016731074, session 09 (wave 5), branch `genie-build-marine_lr_v2` (head 316e120). Bundle `marine_lr_v2-ontology-genie-agents`, target `dev`, engine direct. Rendered from `docs/registration/resolved_target.json` (catalog `crb_we_marine_uat`, schema `dev_ethan_lee_semantic_v2`, warehouse `5515d771ccfdc65c`).

| resource key | space id | deploy time (UTC) | probe question | attachment type | query state | error |
|---|---|---|---|---|---|---|
| marine_cargo_loss_ratio_agent | 01f1fa8cf5da18bc8adb48cb692ec77e | 2026-12-18T02:44:35Z | What is the gross incurred loss ratio on written premium by underwriting year? | query (+ text) | SUCCEEDED | |

* Deploy: `Created genie_spaces.marine_cargo_loss_ratio_agent` (1 created, 0 changed, 0 deleted). Space `create_time` = `update_time` = 2026-12-18T02:44:35.230Z, after this build run started and after the deploy command started (02:44:31Z).
* Space title `[dev ethan_lee] Marine Cargo Loss Ratio Agent`, URL https://adb-7405610132179364.4.azuredatabricks.net/genie/rooms/01f1fa8cf5da18bc8adb48cb692ec77e
* Probe conversation `01f1fa8d0221120c9b922f4a902aeb48`, message `01f1fa8d024b1961b1d818ef9075da3f`, status COMPLETED in about 19 s. Generated SQL used `MEASURE(`Gross Incurred Loss Ratio (Written Premium)`)` grouped by `Underwriting Year` from `mv_marine_cargo_loss_ratio_policy`; the answer covered 6 underwriting years (e.g. 2021 46.3%, 2022 3.5%).

## Checks
| check | result |
|---|---|
| agent_probe | pass (1/1 agents returned a SUCCEEDED query attachment) |
| geniespace render --params docs/registration/resolved_target.json --check | pass (rc 0; schema and 2 identifiers resolve) |
| bundle validate --strict --target dev | pass |
| bundle deploy --target dev | pass |
