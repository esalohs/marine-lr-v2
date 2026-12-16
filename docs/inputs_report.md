# Inputs Report — marine_lr_v2 (marine_cargo_loss_ratio), data engineering

Written by session 01 (wave d0). Read-only checks with SDK `genie_ontology_modeled_knowledge_sdk` 0.1.4 (installed from the released wheel) as the build run-as user.

## Config

`sdk_config.json` — `validate_config`: **0 errors**, 0 warnings.

| Field | Value |
|---|---|
| domain_name | `marine_cargo_loss_ratio` |
| target_catalog | `crb_we_marine_uat` |
| target_schema | `published_v2` |
| source_schemas (semantic layer) | `crb_we_marine_uat.dev_ethan_lee_published_v2` (created later by the pipeline; not found today, expected) |
| source_catalog_for_reads / source_schema_for_reads | `crb_we_marine_uat` / `dev_ethan_lee_published_v2` |
| warehouse_id | `5515d771ccfdc65c` |
| max_metric_views_per_agent | 30 |
| skills | `crb_we_genie_build_waves_uat.dev_ethan_lee_ontology_sdk`: ontology_agent_curation, ontology_context_extraction, ontology_deep_eda, ontology_domain_research, ontology_mv_synthesis, ontology_tuning |
| pages_domain_id | `domains/024915a2-f501-4792-b1b9-9d85c91b18d0` |
| sdk_distribution | `wheel` |

Request (from `docs/plans/de_sources.json`): Give us marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD. Track general average claims separately.

SDK skills: all six (`ontology-domain-research`, `ontology-context-extraction`, `ontology-deep-eda`, `ontology-mv-synthesis`, `ontology-agent-curation`, `ontology-tuning`) are in the session's skill list.

Note: `target_schema` is `published_v2`, while the destination published schema (and `source_schemas`) is `dev_ethan_lee_published_v2`. `crb_we_marine_uat.published_v2` does not exist. Metric views would register in a different schema from the published tables they read. Raised to the owner (not an access problem).

## Source tables

Expanded from `de_sources.json` (`expand_tables` on a temporary config; `check_access`: 0 problems). Each table was also read with `SELECT * ... LIMIT 1`. 12 tables, all readable.

### Claims and policy sources

Schema `crb_we_di_uat.published`:

* `crb_we_di_uat.published.claim_policy` — 8 columns (materialized view)
* `crb_we_di_uat.published.claims_stats_claim_lines` — 18 columns (materialized view)
* `crb_we_di_uat.published.claims_stats_policy_summary` — 15 columns (materialized view)
* `crb_we_di_uat.published.contract_check_results` — 6 columns (managed)
* `crb_we_di_uat.published.loss_claims` — 24 columns (materialized view)
* `crb_we_di_uat.published.loss_claims_financial_detail` — 28 columns (materialized view)
* `crb_we_di_uat.published.report_parse_results` — 5 columns (managed)
* `crb_we_di_uat.published.test_results` — 8 columns (managed)

Schema `crb_we_di_uat.raw`:

* `crb_we_di_uat.raw.client_party` — 4 columns (managed)
* `crb_we_di_uat.raw.eclipse_loss` — 47 columns (managed)
* `crb_we_di_uat.raw.fx_rates` — 4 columns (managed)
* `crb_we_di_uat.raw.pas_policy` — 10 columns (managed)

## Controls

| Control | Path | Readable | Format | Notes |
|---|---|---|---|---|
| client_incurred_claims (authoritative) | `/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/` | yes | csv (header row) | 1 file `client_incurred_claims_2026-12-10.csv` (10,372 bytes), 220 rows. Header: `client_id,underwriting_year,currency_code,incurred,paid,outstanding,as_of_date`. Declared keys and measures all present; `as_of_date` = 2026-12-10 matches declared `as_of`. Tolerance relative 0.001, absolute 1.0; currency native |

## Destination

Catalog `crb_we_marine_uat`: exists; owner is the build user `ethan.lee@databricks.com` (owner holds all privileges, including `USE CATALOG` and `CREATE SCHEMA`).

| Schema | State |
|---|---|
| `crb_we_marine_uat.dev_ethan_lee_transform_v2` | does not exist; creatable (build user owns the catalog) |
| `crb_we_marine_uat.dev_ethan_lee_published_v2` | does not exist; creatable (build user owns the catalog) |

## Supplemental inputs

None declared (`sdk_config.json` has no `supplemental_volume_dirs` or `dashboard_inputs`).

## Access problems

none

## Date

2026-12-16 (job run 515527076274713)
