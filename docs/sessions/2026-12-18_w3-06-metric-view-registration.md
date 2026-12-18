# Session 06 (wave 3): Metric View Registration & Smoke Tests

Job run 594171174737290, mode edit (allow_deploy, allow_execute), continuation 0. Branch `genie-build-marine_lr_v2` confirmed read-only (`.git/HEAD`). No Git commands. No memory writes.

## Result: BLOCKED (deploy failed on a schema name collision)

## Prerequisites checked
* `ontology-metric-views/.databricks/bundle/dev/variable-overrides.json` present (not printed or edited).
* SDK wheel 0.1.4 present at `<sdk_volume_path>/releases/0.1.4/` (manual prereq P-wheel met).
* `metric_views/manifest.json`: 2 entries (`mv_marine_cargo_loss_ratio_claim_financials`, `mv_marine_cargo_loss_ratio_policy`) from session 05.

## What ran
1. `bundle validate --strict --target dev` from `ontology-metric-views/`: Validation OK.
2. `bundle deploy --target dev`: FAILED.
   `Error: cannot create resources.schemas.ontology_schema: Schema 'dev_ethan_lee_published_v2' already exists (400 SCHEMA_ALREADY_EXISTS); cannot create resources.jobs.register_metric_views: dependency failed: resources.schemas.ontology_schema`
   Files: 0 uploaded. Nothing was created (schema, grants and job all failed), so there is no deployed job ID.
3. `bundle run register_metric_views` was not run (job does not exist).

## Root cause
The bundle's `ontology_schema` resource is `${var.catalog}.${var.schema_name}`. `schema_name` defaults to `published_v2` (scaffolded from `sdk_config.json` `target_schema: published_v2`), and development mode prefixes it to `dev_ethan_lee_published_v2`. That is exactly the **published schema of the DE pipeline** (`data-pipelines/databricks.yml` dev `published_schema: dev_ethan_lee_published_v2`, also the `sdk_config.json` `source_schemas` entry), which already exists and holds the published tables. So the metric-views bundle tries to create a schema that the DE pipeline already populated.

The fix is outside this session's `owned_paths` (`docs/registration/**`), and the overrides file must not be edited by the build. Not attempted on purpose:
* `bundle deployment bind ontology_schema ...`: would put the DE published schema under this bundle's management (its grants resource would replace schema grants, and a destroy would drop the published tables). Not approved and unsafe.
* Changing `schema_name` / `sdk_config.json`: not owned.

## Request to the owner (pick one)
* **Recommended:** set a distinct ontology schema in `ontology-metric-views/.databricks/bundle/dev/variable-overrides.json`, e.g. `"schema_name": "ontology_v2"` (becomes `dev_ethan_lee_ontology_v2`), and align `sdk_config.json` `target_schema` to the same name so later stages (agents, `resolved_target.json`) agree. Then continue the build from wave 3.
* Or, if metric views must live next to the published tables, have the build bind the existing schema (owner-approved `bundle deployment bind`) and remove the bundle's `grants` on it; this ties the DE schema's lifecycle to this bundle and is not recommended.
* Upstream (SDK/scaffold): the run-de scaffold should not default the ontology `target_schema` to the published schema name, or should warn when they collide.

## Files
* `docs/registration/registration_results.md` and `resolved_target.json` NOT written: the job never ran and the target schema is not settled (writing them would mislead wave 4).

## Checks
| check | result |
|---|---|
| branch | pass |
| overrides present / wheel 0.1.4 present | pass |
| bundle validate --strict (dev) | pass |
| bundle deploy (dev) | fail (SCHEMA_ALREADY_EXISTS) |
| registration_job / mv_smoke / resolved_target | skipped (blocked) |
