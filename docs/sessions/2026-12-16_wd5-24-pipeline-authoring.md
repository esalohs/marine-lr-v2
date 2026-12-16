# Session 24 (wave d5): Author the transform and published pipeline

Job run 840386869272664, mode edit, continuation 0. Branch `genie-build-marine_lr_v2` confirmed (git folder HEAD and Repos API). No Git commands, no deploy, no pipeline run.

## What was built

Bundle `data-pipelines/` (`marine_lr_v2_data_pipelines`):

* `databricks.yml`: variables `catalog`, `transform_schema`, `published_schema`, `source_catalog`, `fx_rate_type` (default ECLIPSE); target `dev` (`mode: development`, default) sets the values from `docs/plans/de_sources.json`. No defaults for catalog/schemas, so another target must set its own.
* `resources/de_pipeline.pipeline.yml`: resource key `de_pipeline`, name `marine_lr_v2_pipeline`, serverless, `continuous: false`, default publishing mode (catalog + transform schema as defaults), variables passed via `configuration`.
* `src/transformations/transform_layer.py`: policy, client, eclipse_claim_attributes, claim, fx_rate, claim_financial, each with `<t>_prepared` / `<t>_validated` temp views and a `<t>_quarantine` MV (`_dq_rule`, `_dq_loaded_at`).
* `src/transformations/published_layer.py`: dim_policy, dim_client, fact_claim_financial, fact_policy_loss_ratio (fully qualified in the published schema).
* `README.md`: tables per layer, every expectation, every Gate 1 decision with its implementation.
* `.gitignore`: `.databricks/`, `__pycache__/`.

## Decisions

* Python, not SQL: catalog/schema variables reach the code via `spark.conf.get`, and one helper (`register_table`) gives every transform table the same prepared -> validated -> table + quarantine shape.
* Lookup rules (claim exists in policy, claim number in published model, fx available) are computed as `_` check columns in the prepared view, because expectations cannot contain subqueries; the published table keeps only the designed columns.
* `amounts_not_null` also requires no current detail row with a null total (a sum would hide it).
* `dim_policy.gross_premium_usd` is converted at the latest claim valuation date (design says "same fx rule" without naming a date for premium); all premiums are USD so the rate is 1 today.
* `fact_policy_loss_ratio.client_party_id` = max over the policy's claims (design: exactly one client per policy with claims).
* "general average" matched with a case-insensitive `contains` (same as the design's `RLIKE 'general average'` for this literal pattern).

## Checks

* `databricks bundle validate --strict --target dev` in `data-pipelines/`: Validation OK. Resolved name `[dev ethan_lee] marine_lr_v2_pipeline`, catalog `crb_we_marine_uat`, schema `dev_ethan_lee_transform_v2`, glob `src/transformations/**`.
* Logic check outside the pipeline (both files executed with the `dp` decorators mocked, expectations applied as filters, on serverless, read-only):
  * Row counts: policy 219, client 48, eclipse_claim_attributes 223 (227 prepared), claim 223, fx_rate 7578, claim_financial 224, dim_policy 219, dim_client 48, fact_claim_financial 224, fact_policy_loss_ratio 219.
  * No fail rule fired. Drops: only claim_in_published_model (4 claim numbers, 82 movement rows) -> eclipse_claim_attributes_quarantine 4 rows; all other quarantines 0. Warn: one_location_per_claim 1.
  * Conveyance: Canada to Finland 111, Fictional Harbour Terminal 112 (label shown truncated as "Fictional Harbour..." in the check output; full name from the design). General average claims: 1.
  * USD incurred by underwriting year equals the design table (2021 21,085,658.35 ... 2026 0.00; total 25,233,969.99; premium 136,000,000.00). 10 policies with null client, premium 5,000,000.00.
  * FX: all fact rows use ECLIPSE 2026-11-30 (USD 84, GBP 77, EUR 63 rows).
  * Control client_incurred_claims: full outer join on 220 keys, 0 one-sided, max abs difference 0.0 on incurred, paid, outstanding.
* Not checked: a real pipeline dry run / update (session 25 deploys and runs; this session may not deploy). Expectation semantics for NULL results in the real pipeline may differ slightly from the mock.

## Requests

None.
