# Session 08 (wave 4): Genie Agent Curation

Build run 929557016731074, branch `genie-build-marine_lr_v2`, SDK 0.1.4 (wheel from the sdk_wheels volume, releases/0.1.4). Mode edit + allow_execute. No deploy, no Git, no Genie API writes.

## Agent plan
* Registered views (docs/registration/registration_results.md): 2, `mv_marine_cargo_loss_ratio_claim_financials` (subdomain `claims`) and `mv_marine_cargo_loss_ratio_policy` (subdomain `loss_ratio`).
* `max_metric_views_per_agent` = 30, so `effective_max_per_agent` = 30. `plan_agents` returned **one agent**, `marine_cargo_loss_ratio_agent`, with both views. No config warning: the value is not above 30.

## Agent content (`ontology-genie-agents/agents/marine_cargo_loss_ratio_agent.geniespace.json`)
* 9 sample questions from the 02_kpi_definitions.md KPIs: gross incurred loss ratio by underwriting year, top clients by loss ratio, written premium and incurred loss by year, conveyance split and share, general average and the loss ratio excluding it, paid and outstanding by claim status, frequency and severity, paid-to-incurred, open claims by client.
* 1 text instruction: when a user says 'loss ratio' with no qualifier, use Gross Incurred Loss Ratio (Written Premium) and state the written premium basis. Reason: the policy view has 4 loss ratio measures (gross, net, paid, excl GA), so an unqualified term is still ambiguous after the view metadata. Nothing else is restated.
* 1 example SQL (ranking, multi-step): top 5 clients by gross incurred loss ratio with `MEASURE()`. Each SQL line ends in a newline, because the lines are joined as-is. A first version without the newlines concatenated into invalid SQL (`..._policyGROUP BY`); I found this with EXPLAIN and fixed it before writing the final file.
* Join specs: none. data_model_summary.md has no verified_cardinality row between the two views' grains (fact_claim_financial and fact_policy_loss_ratio). Its rows cover the source tables only.
* No business rules in docs/context/ needed an instruction (it has only 00_source_inventory.md).
* I wrote the file with the workspace import API (RAW, overwrite) and checked a sha256 read-back against `space_to_json`. Identifiers are tokenized; the file has no literal catalog, schema or warehouse id.

## Resources and domain manifest
* `resources/genie_agents.yml`: replaced the template `ontology_agent` entry with `marine_cargo_loss_ratio_agent` (same warehouse, parent_path and permissions; file_path `../.rendered/marine_cargo_loss_ratio_agent.geniespace.json`). The project had no placeholder `agents/ontology_agent.geniespace.json`, so no deletion request was needed.
* `docs/domain_manifest.yml`: written with `write_domain_manifest`. It is a **proposal only**: domain `marine_cargo_loss_ratio`, with subdomains `claims` and `loss_ratio` both pointing at the one agent. No domain was created.

## Checks
| check | result |
|---|---|
| validate_space | pass (0 errors, 2 tables, 9 questions) |
| no literal catalog/schema/warehouse in committed file | pass |
| render agents .rendered --params docs/registration/resolved_target.json --check | pass (rc 0: target schema and 2 identifiers resolve) |
| EXPLAIN rendered example SQL on warehouse 5515d771ccfdc65c | pass (physical plan). The query also ran: 5 rows, top client Prairie Grain Co with ratio 0.736 |
| bundle validate --strict --target dev (ontology-genie-agents) | pass (Validation OK) |

## Notes
* The render CLI fails in a subprocess on serverless (`default auth: runtime: 'NoneType' object has no attribute 'parent_header'`), so I ran the same `geniespace.main([...render... --check])` in the notebook process. This is a possible SDK/runtime usability note for the owner.
* `.rendered/` (gitignored) was produced by the render step, as the README requires for validate.
