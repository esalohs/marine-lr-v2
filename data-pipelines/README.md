# marine_lr_v2 data pipeline

Lakeflow Spark Declarative Pipeline bundle that builds the transform and published tables of
`docs/design/pipeline_design.md`, as signed off at Gate 1 round 1 (`reviews/decisions.yaml`).
Written by session 24 (wave d5). Deployed and run by session 25 (wave d6); not deployed here.

## Layout

| Path | Content |
|---|---|
| `databricks.yml` | Bundle `marine_lr_v2_data_pipelines`, variables, target `dev` (`mode: development`) |
| `resources/de_pipeline.pipeline.yml` | Pipeline resource `de_pipeline`, name `marine_lr_v2_pipeline` (deployed as `[dev <user>] marine_lr_v2_pipeline`), serverless, triggered, default publishing mode |
| `src/transformations/transform_layer.py` | Transform tables, expectations and quarantine tables |
| `src/transformations/published_layer.py` | Published tables |

Bundle variables (no catalog or schema is hard-coded in the source; a production target sets its own):

| Variable | dev value | Use |
|---|---|---|
| `catalog` | `crb_we_marine_uat` | pipeline catalog; published table names |
| `transform_schema` | `dev_ethan_lee_transform_v2` | pipeline default schema: transform and quarantine tables |
| `published_schema` | `dev_ethan_lee_published_v2` | published tables (fully qualified names) |
| `source_catalog` | `crb_we_di_uat` | source schemas `raw` and `published` (read as Delta tables, batch) |
| `fx_rate_type` | `ECLIPSE` (default) | FX rate type for USD conversion |

The variables reach the Python source through the pipeline `configuration` (`spark.conf.get`).

## Tables per layer

All datasets are materialized views (sources are batch reads of existing Delta tables).

Transform (`${transform_schema}`):

| Table | Grain | Source |
|---|---|---|
| `policy` | policy (`policy_id`) | `raw.pas_policy` left join `published.claim_policy` on `pas_policy_id = policy_id` |
| `client` | local party (`party_id`) | `raw.client_party` |
| `eclipse_claim_attributes` | broker claim number | `raw.eclipse_loss` aggregated per `BrokerClaimNumber` |
| `claim` | claim (`claim_id`) | `published.loss_claims` + `eclipse_claim_attributes` |
| `fx_rate` | currency, effective date | `raw.fx_rates` where `rate_type = ${fx_rate_type}` |
| `claim_financial` | claim, currency, valuation date | `published.loss_claims_financial_detail` where `is_current`, summed |
| `<table>_quarantine` (one per table above) | rejected row x failed drop rule | the table's prepared rows |

Published (`${published_schema}`):

| Table | Grain | Fed by |
|---|---|---|
| `dim_policy` | policy (219, incl. 10 nil-claim) | `policy`, `fx_rate` |
| `dim_client` | party (48) | `client` |
| `fact_claim_financial` | claim, claim currency, valuation date (224) | `claim_financial`, `claim`, `policy`, `fx_rate` |
| `fact_policy_loss_ratio` | policy (219) | `dim_policy`, `fact_claim_financial` |

Each transform table is built from two pipeline-private temporary views: `<table>_prepared` (cleaned
columns plus `_`-prefixed check columns for lookups that an expectation cannot express as a subquery)
and `<table>_validated` (the expectations). The table itself keeps only the designed columns.

## Expectations

One per rule in the design, with the design's action. `fail` stops the update; `drop` removes the row
from the table and writes it to `<table>_quarantine` with `_dq_rule` (rule name) and `_dq_loaded_at`
(one quarantine row per failed rule; a NULL rule result counts as failed); `warn` keeps the row and
records the metric.

| Table | Rule | Action | Condition (as implemented) |
|---|---|---|---|
| policy | policy_id_not_null | fail | `policy_id IS NOT NULL` |
| policy | policy_in_register | drop | `claim_policy_id IS NOT NULL` |
| policy | premium_non_negative | drop | `gross_premium >= 0` |
| policy | premium_currency_present | drop | `premium_currency_code IS NOT NULL` |
| policy | dates_ordered | drop | `inception_date <= expiration_date` |
| policy | uw_year_matches_register | warn | `year(claim_policy.policy_effective_date) = underwriting_year` |
| client | party_id_not_null | fail | `party_id IS NOT NULL` |
| client | party_name_present | warn | `party_name IS NOT NULL AND trim(party_name) <> ''` |
| eclipse_claim_attributes | claim_in_published_model | drop | broker claim number exists in `published.loss_claims` |
| eclipse_claim_attributes | one_location_per_claim | warn | `count(DISTINCT LocationName) = 1` |
| claim | claim_id_not_null | fail | `claim_id IS NOT NULL` |
| claim | claim_has_policy | drop | `claim_policy_id` exists in `transform.policy` |
| claim | claim_has_client | drop | `client_party_id` exists in `transform.client` |
| claim | client_not_broker_office | warn | client `is_broker_office` is not true |
| claim | close_date_matches_status | warn | `(claim_status_code = 'Open') = (close_date IS NULL)` |
| fx_rate | rate_positive | drop | `rate_to_usd > 0` |
| fx_rate | usd_is_one | warn | `currency_code <> 'USD' OR rate_to_usd = 1` |
| fx_rate | key_unique | fail | one row per (`currency_code`, `rate_type`, `effective_date`) |
| claim_financial | amounts_not_null | drop | incurred, paid, outstanding, recovered totals not null (also no detail row with a null total, which a sum would hide) |
| claim_financial | incurred_equals_paid_plus_outstanding | drop | `abs(incurred_total - (paid_total + outstanding_total)) <= 0.01` |
| claim_financial | incurred_equals_components | warn | `abs(incurred_total - (incurred_claim + incurred_expense)) <= 0.01` |
| claim_financial | non_negative_amounts | warn | all four totals `>= 0` |
| claim_financial | claim_exists | drop | `claim_id` exists in `transform.claim` |
| claim_financial | currency_has_fx | drop | an `fx_rate` row exists for the currency on or before `valued_as_of` |

Expected today (checked by session 24 with the same code run outside the pipeline): no fail rule
fires; only `claim_in_published_model` drops rows (4 broker claim numbers, 82 Eclipse movement rows);
`one_location_per_claim` warns on 1 claim. Quarantine tables are empty except
`eclipse_claim_attributes_quarantine` (4 rows).

## Gate 1 answers and where they are implemented

| Decision | Answer | Implementation |
|---|---|---|
| `source_table_scope` | the 7 tables | the only sources read: `published.claim_policy`, `published.loss_claims`, `published.loss_claims_financial_detail`, `raw.pas_policy`, `raw.client_party`, `raw.fx_rates`, `raw.eclipse_loss` |
| `failed_join_eclipse_loss_to_client_party` | accept | no join on `global_party_id`; the client is `loss_claims.client_party_id = client.party_id` (`claim`); `global_party_id` is informational in `client` / `dim_client` |
| `eclipse_unmatched_claims` | accept | drop rule `claim_in_published_model` on `eclipse_claim_attributes`; the 4 claims go to its quarantine table and nowhere else |
| `conveyance_source` | risk_location_label | `claim.conveyance` = most frequent Eclipse location label of the claims on the same `risk_location_id` (ties alphabetical); carried to `fact_claim_financial` |
| `conveyance_data` | proceed_without | no vessel / voyage column; conveyance is the risk location label only |
| `general_average_rule` | description_text_published_or_eclipse | `claim.is_general_average` = `loss_claims.description` contains "general average" (case-insensitive) OR any Eclipse movement description does; `fact_policy_loss_ratio` splits `incurred_general_average_usd` / `incurred_excl_general_average_usd` |
| `recoveries_basis` | booked_recoveries_published_recovered_total | `claim_financial.incurred_net = incurred_total - recovered_total`; published as `incurred_net` / `incurred_net_usd` |
| `premium_basis` | gross_premium_as_written_premium | `policy.gross_premium` (PAS gross premium) is the denominator in `dim_policy` / `fact_policy_loss_ratio` |
| `earned_premium_data` | proceed_without | no earned or adjusted premium column |
| `original_currency_loss_ratio` | original_currency_amounts_usd_ratio_only | `fact_claim_financial` carries original-currency amounts (`incurred_gross`, `paid`, `outstanding`, `recovered`, `incurred_net`) and their `_usd` versions; `fact_policy_loss_ratio` is USD only; ratios are left to the metric views |
| `fx_rate_type` | ECLIPSE | bundle variable `fx_rate_type` (default `ECLIPSE`) filters `fx_rate` |
| `fx_conversion_date` | valuation_date | `fact_claim_financial`: latest `fx_rate` on or before `valued_as_of` (`fx_rate_date` recorded; today 2026-11-30 for EUR, GBP, USD) |
| `underwriting_year_rule` | year_of_policy_inception | `policy.underwriting_year = year(inception)`; carried to `dim_policy`, `fact_claim_financial`, `fact_policy_loss_ratio` |
| `nil_claim_policy_client` | unassigned | `fact_policy_loss_ratio.client_party_id` is null for the 10 nil-claim policies (label `Unassigned` downstream); their premium stays in the denominator with 0 claim amounts |

## Notes

* `dim_policy.gross_premium_usd` uses the latest rate on or before the claim valuation date
  (`max(claim_financial.valued_as_of)`, today if none), so premium and claims share one rate date. All
  219 premiums are USD today, so the rate is 1.
* `fact_policy_loss_ratio.client_party_id` takes `max(client_party_id)` over the policy's claims; the
  design states every policy with claims has exactly one client.
* USD amounts keep full decimal precision (no rounding per row).
* Checked outside the pipeline by session 24 (same code, decorators mocked): USD incurred by
  underwriting year equals the design table (total 25,233,969.99; premium 136,000,000.00), and the
  native-currency totals reproduce the `client_incurred_claims` control on all 220 keys with 0 difference.
