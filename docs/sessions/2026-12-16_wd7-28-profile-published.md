# Session 28 (wave d7): Profile the published tables for the semantic layer

Job run 247035117893071, mode edit (allow_execute), continuation 0. Branch `genie-build-marine_lr_v2` confirmed on the Git folder (HEAD cdf7934). No Git commands run. Method: `ontology-deep-eda` skill, as session 04, on the published schema only.

## Scope

The 4 published materialized views in `crb_we_marine_uat.dev_ethan_lee_published_v2` (de_sources.json destination; sdk_config.json `source_schemas`): dim_policy (219), dim_client (48), fact_claim_financial (224), fact_policy_loss_ratio (219). The 4 internal `__materialization_mat_*` backing tables in the same schema are pipeline internals and were not profiled.

## Findings

* Grains verified (pattern C): dim_policy / fact_policy_loss_ratio by policy_id, dim_client by party_id, fact_claim_financial by (claim_id, currency_code); 223 claims, 1 claim with two currency rows.
* 5 joins verified (pattern G, D, D2): 4 many_to_one, 1 one_to_one (fact_policy_loss_ratio to dim_policy). Orphan rate 0 everywhere; 10 null client keys on nil-claim policies in fact_policy_loss_ratio.
* Cross-fact tie-out: incurred_gross_usd 25,233,969.99 and paid_usd 25,158,569.99 equal in both facts; claim_count sum 223 = distinct claims; premium 136,000,000 equal in fact_policy_loss_ratio and dim_policy; underwriting_year and client agree across tables.
* For metric view synthesis (session 05): recoveries are 0 (net = gross); accident_year = underwriting_year on every row; conveyance has no premium at its grain (8 policies have claims on both conveyances), so loss ratio by conveyance needs a design decision; 1 GA claim only; 2026 is immature; one 20.01M claim is ~79% of incurred; native amounts are mixed-currency.
* Cadence: DESCRIBE HISTORY/DETAIL are not supported on materialized views; used refresh information from DESCRIBE TABLE EXTENDED (MANUAL schedule, last refreshes 2026-12-16 14:58 UTC).
* No declared constraints. Lineage/usage counts available; usage too thin (1 query shape) for filter-column extraction.

## Files created

* `docs/data_profiles/published/dim_policy.md`
* `docs/data_profiles/published/dim_client.md`
* `docs/data_profiles/published/fact_claim_financial.md`
* `docs/data_profiles/published/fact_policy_loss_ratio.md`
* `docs/data_profiles/published/data_model_summary.md`

## Checks

* One profile per published table, each with Grain, Primary key, Columns (null_rate, distinct), Figures exact: pass.
* Every join row has verified_cardinality and query_used; each query_used re-executed from the file and the cardinality re-derived: pass (5/5).
* No sensitive values: party_name marked sensitive (values withheld); file scan for every party_name value: 0 matches: pass.
* Read-only SQL only (SELECT, DESCRIBE, information_schema, system tables): pass.

## Requests

None. Session 05 should read `docs/data_profiles/published/data_model_summary.md` (data quality flags table) for the conveyance-premium and Unassigned-client points.
