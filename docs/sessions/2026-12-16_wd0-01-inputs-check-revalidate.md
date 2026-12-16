# Session 01 (wave d0) — Inputs check (re-validation)

Run 722153674521064, job 622301735375313, continuation 0. Mode `edit` with `allow_execute`. Workflow `hybrid`; Git folder on `genie-build-marine_lr_v2` (`.git/HEAD`; wave_d0_sync SYNC_UP_TO_DATE at 2d996d44c36a). No Git commands run.

## Already completed

This session passed in run 515527076274713 (summary `docs/sessions/2026-12-16_wd0-01-inputs-check.md`, `docs/inputs_report.md`). Per the runner's "session already done" rule, the outputs were re-validated and no files were changed.

## Re-validation (this run)

* SDK installed from the released wheel `releases/0.1.4`; `__version__` = 0.1.4.
* `validate_config(sdk_config.json)`: 0 errors. Temporary config with `de_sources.json` schemas `crb_we_di_uat.raw`, `crb_we_di_uat.published`: `validate_config` 0 errors, `expand_tables` 12 tables, `check_access` 0 problems.
* All 12 tables read with `SELECT * LIMIT 1`; column counts identical to `docs/inputs_report.md` (8, 18, 15, 6, 24, 28, 5, 8, 4, 47, 4, 10).
* Control `client_incurred_claims`: 1 CSV (`client_incurred_claims_2026-12-10.csv`, 10,372 bytes), 220 rows, header has all declared keys and measures, `as_of_date` 2026-12-10.
* Destination `crb_we_marine_uat` exists, owner is the run-as user `ethan.lee@databricks.com`; `dev_ethan_lee_transform_v2` and `dev_ethan_lee_published_v2` still do not exist (creatable by the catalog owner).
* Supplemental inputs: none declared.
* Six SDK skills present in the session's skill list.

## Findings

* Still open: `sdk_config.json` `target_schema` = `published_v2` (does not exist) while the published schema / `source_schemas` = `dev_ethan_lee_published_v2`. Metric views (wave 3) would register in a different schema from the tables they read. Re-raised to the owner; not blocking d0.

## Checks

* validate_config: pass
* SDK skills present: pass
* inputs_report lists every expanded table (12/12): pass
* Control paths readable: pass
* Destination schemas exist or creatable: pass
* Access problems none: pass

## Files

* none changed (`docs/inputs_report.md` still accurate)

## Requests

* owner: confirm `sdk_config.json` `target_schema` (`published_v2` vs `dev_ethan_lee_published_v2`); fix in `project.yaml` / `init` if unintended.
