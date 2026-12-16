# Session 01 (wave d0) — Inputs check

Run 515527076274713, job 622301735375313, continuation 0. Mode `edit` with `allow_execute`. Workflow `hybrid`; Git folder on `genie-build-marine_lr_v2` (`.git/HEAD`, wave_d0_sync at 94698f90956e). No Git commands run.

## What was done

* Installed SDK from `/Volumes/crb_we_genie_build_waves_uat/dev_ethan_lee_ontology_sdk/sdk_wheels/releases/0.1.4/...whl`; `__version__` = 0.1.4.
* `validate_config(sdk_config.json)`: 0 errors, 0 warnings.
* Temporary config (not saved) with `de_sources.json` schemas `crb_we_di_uat.raw`, `crb_we_di_uat.published` as `source_schemas`: `validate_config` 0 errors, `check_access` 0 problems, `expand_tables` 12 tables; each read with `SELECT * LIMIT 1` (all readable).
* Control `client_incurred_claims`: volume path listable, 1 CSV, 220 rows, header has all declared keys/measures, as_of 2026-12-10 matches.
* Destination `crb_we_marine_uat` exists, owned by the build user; `dev_ethan_lee_transform_v2` and `dev_ethan_lee_published_v2` do not exist yet and are creatable (catalog owner).
* Supplemental inputs: none declared.
* Six SDK skills present in the skill list.
* Wrote `docs/inputs_report.md`.

## Findings

* `sdk_config.json` `target_schema` = `published_v2`, but the destination published schema / `source_schemas` = `dev_ethan_lee_published_v2`. `crb_we_marine_uat.published_v2` does not exist. Metric view registration (wave 3) would target a different schema from the published tables. Likely the dev prefix is applied to source_schemas but not target_schema by `wtw-agentic-de init`. Raised to the owner; not blocking d0.
* Semantic-layer `check_access` on `sdk_config.json` itself fails on `dev_ethan_lee_published_v2` (not yet created) — expected per plan.

## Checks

* validate_config: pass (0 errors)
* SDK skills present: pass
* inputs_report lists every expanded table (12/12) and all 7 sections: pass
* Control paths readable: pass
* Destination schemas exist or creatable: pass
* Access problems none: pass

## Files

* `docs/inputs_report.md` (created)

## Requests

* owner: check `sdk_config.json` `target_schema` (`published_v2` vs `dev_ethan_lee_published_v2`); fix in `project.yaml` / `init` and rerun if unintended.
