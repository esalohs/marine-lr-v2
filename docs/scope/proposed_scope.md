# Proposed Source Scope — marine_lr_v2 (marine_cargo_loss_ratio)

Written by session 20 (wave d1, job run 722153674521064). Read-only SQL on serverless (`information_schema`, aggregate `SELECT`s). Gate 1 asks the data owner to confirm this list.

Request (from `docs/plans/de_sources.json`): Give us marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD. Track general average claims separately.

Pinned decisions: none (`de_sources.json` `pinned_decisions` is empty; `reviews/decisions.yaml` does not exist yet), so every table below is a proposal.

Method: row counts are `COUNT(*)`. A key is a column (or column set) where `COUNT(DISTINCT ...)` equals the row count and no value is null. Last modified is `information_schema.tables.last_altered`. Date ranges are `MIN`/`MAX`. Pipeline-internal tables (`__materialization_*`, 5 in `crb_we_di_uat.published`) were skipped and are not listed. No row-level values from name or description columns were read or recorded; only distinct counts and counts of matching rows.

Summary: 12 tables, 7 include, 5 exclude.

## Claims and policy sources (`crb_we_di_uat.raw`, `crb_we_di_uat.published`)

| table | layer | rows | keys | recommended | reason |
|---|---|---|---|---|---|
| `crb_we_di_uat.published.claim_policy` | published (materialized view) | 219 | `claim_policy_id`; `claim_policy_key`; `pas_policy_id`; `policy_number` | include | Policy register (one row per PAS policy, including nil-claim years); bridges `loss_claims.claim_policy_id` to `pas_policy`; effective dates give the underwriting year |
| `crb_we_di_uat.published.loss_claims` | published (materialized view) | 223 | `claim_id`; `claim_key`; `loss_id`; `carrier_claim_number`; `broker_claim_number` | include | Curated claim grain with `client_party_id` (insured client), `claim_policy_id`, `risk_location_id`, accident and close dates |
| `crb_we_di_uat.published.loss_claims_financial_detail` | published (materialized view) | 447 | `loss_claims_financial_detail_id`; `loss_claims_financial_detail_key`; `claim_movement_settlement_id`; `claim_party_role_relationship_id` | include | Native-currency incurred / paid / outstanding and recovered amounts per claim, participation and currency (223 distinct `claim_id`); gives gross and net of recoveries in original currency |
| `crb_we_di_uat.raw.pas_policy` | raw | 219 | `policy_id`; `policy_number` | include | Only source of `gross_premium` with `currency_code` and `hereto_share_pct` (loss ratio denominator); no published copy carries native premium |
| `crb_we_di_uat.raw.client_party` | raw | 48 | `party_id`; `party_name` | include | Client dimension for `loss_claims.client_party_id`; `is_broker_office` separates broker offices from insured clients |
| `crb_we_di_uat.raw.fx_rates` | raw | 30,312 | (`currency_code`, `rate_type`, `effective_date`) | include | Only FX source for the USD view; 4 rate types (ECLIPSE, CLOSE, CRRNT, AVG), 7,578 rows each, effective 2020-01-01 to 2026-11-30 |
| `crb_we_di_uat.raw.eclipse_loss` | raw | 4,553 | `LossId`; `LossKey` | include | Movement-level source of the published claim tables (227 distinct broker claim numbers, 209 policies). Needed for what the published layer drops: recovery split (salvage / subrogation / indemnity / estimated), loss location text (only conveyance proxy) and the general average marker (14 rows mention it in claim or participation text). Duplicate of `loss_claims` + `loss_claims_financial_detail` for everything else; use the published tables first |
| `crb_we_di_uat.published.claims_stats_claim_lines` | published (materialized view, report-shaped) | 449 | (`policy_number`, `broker_claim_number`, `interest`, `kind`, `currency_code`) | exclude | Report-ready lines derived from the same claims; duplicate of `loss_claims_financial_detail`. Useful as a cross-check: its `interest` has a `general average` value on 1 line |
| `crb_we_di_uat.published.claims_stats_policy_summary` | published (materialized view, report-shaped) | 219 | `policy_number` | exclude | USD-only renewal-sheet summary with a precomputed `loss_ratio`; no original currency and no recovery split. Keep as a reconciliation reference for the USD loss ratio |
| `crb_we_di_uat.published.contract_check_results` | published (managed, run evidence) | 54 | (`run_id`, `table_name`, `check_name`) | exclude | Data-contract check results of the upstream pipeline; no business measures or dimensions |
| `crb_we_di_uat.published.test_results` | published (managed, run evidence) | 2,007 | (`run_id`, `category`, `scenario`, `check_name`); `tested_at` | exclude | Upstream test and benchmark evidence; no business measures or dimensions |
| `crb_we_di_uat.published.report_parse_results` | published (managed, cache) | 4 | `scenario`; `input_hash`; `pdf_path`; `parsed_at` | exclude | Cache of parsed report PDFs; not claims or policy data |

### Metadata detail

| table | columns | last modified (UTC) | date columns and range |
|---|---|---|---|
| `published.claim_policy` | 8 | 2026-12-10 21:16 | `policy_effective_date` 2021-01-01..2026-01-01; `policy_expiration_date` 2021-12-31..2026-12-31; `etl_updated_date` 2026-12-10 |
| `published.loss_claims` | 24 | 2026-12-10 21:16 | `accident_date` 2021-02-15..2025-02-15; `close_date` 2021-05-15..2026-01-15; `etl_updated_date` 2026-12-10 |
| `published.loss_claims_financial_detail` | 28 | 2026-12-10 21:16 | `valued_as_of` 2026-12-10 (single value); `etl_updated_date` 2026-12-10 |
| `raw.pas_policy` | 10 | 2026-12-10 22:03 | `inception` 2021-01-01..2026-01-01; `expiration` 2021-12-31..2026-12-31 |
| `raw.client_party` | 4 | 2026-12-11 00:52 | none |
| `raw.fx_rates` | 4 | 2026-12-10 22:03 | `effective_date` 2020-01-01..2026-11-30 |
| `raw.eclipse_loss` | 47 | 2026-12-10 22:03 | `PolicyInception` 2021-01-01..2025-01-01; `IncidentDate` 2021-02-15..2025-02-15; `DateClaimOpened` / `ClaimsReported` 2021-02-20..2025-02-20; `MovementDate` / `ActualSettlementDate` / `LastUpdatedDate` 2021-03-01..2026-01-15; `IncidentEndDate`, `CATStartdate`, `CATEnddate` all null |
| `published.claims_stats_claim_lines` | 18 | 2026-12-10 21:16 | `policy_inception` 2021-01-01..2025-01-01; `loss_date` 2021-02-15..2025-02-15 |
| `published.claims_stats_policy_summary` | 15 | 2026-12-10 21:16 | `policy_inception` 2021-01-01..2026-01-01; `valuation_date` 2026-12-10 |
| `published.contract_check_results` | 6 | 2026-12-11 17:53 | `checked_at` 2026-12-10 |
| `published.test_results` | 8 | 2026-12-11 17:53 | `tested_at` 2026-12-10 |
| `published.report_parse_results` | 5 | 2026-12-11 00:52 | `parsed_at` 2026-12-10 |

Layer notes: all table comments say "Synthetic test data. DRAFT — pending Eclipse/data-team confirmation of the documented rules." No `stg__` / `int__` tables exist; `raw` is source-aligned, `published` holds the upstream materialized views. Single-valued columns seen: `eclipse_loss.ClaimType` = Cargo, `ClassOfBusiness` = Marine Cargo, `RiskCode` = V; `loss_claims.coverage_type` = Marine Cargo; `pas_policy.currency_code` = USD (219 of 219); `loss_claims_financial_detail.is_current` = true (447 of 447). Claim currencies in `eclipse_loss`: USD 1,689, GBP 1,564, EUR 1,300 rows.

## Open questions

1. **Conveyance.** No table has a vessel, voyage or conveyance column. The only candidates are location fields (`eclipse_loss.LocationName` / `DetailedLossLocation`, 2 distinct values each; `loss_claims.risk_location_id`, 2 distinct; `claims_stats_claim_lines.location`, 2 distinct), and no location value matched vessel/voyage patterns. Is there a conveyance source, or should location stand in for conveyance?
2. **General average.** There is no general-average flag column. It appears only in free text (14 `eclipse_loss` rows, 1 `loss_claims` description, 2 `claims_stats_claim_lines` descriptions) and as one `interest = 'general average'` line in `claims_stats_claim_lines`. Which rule should mark a claim as general average?
3. **Premium denominator.** `pas_policy.gross_premium` is one amount per policy, all in USD. There is no earned, final adjusted or deposit premium, and no premium in original currency. Is `gross_premium` final adjusted or deposit premium, and is a USD-only denominator acceptable for the original-currency loss ratio?
4. **FX rate type.** `fx_rates` has 4 rate types (ECLIPSE, CLOSE, CRRNT, AVG). `claims_stats_policy_summary` uses `fx_rate_type` with ECLIPSE rates on or before valuation. Which rate type and date (valuation date or transaction date) should the USD view use?
5. **Recoveries.** `loss_claims_financial_detail` has `recovered_*` totals; `eclipse_loss` splits recoveries into salvage, subrogation, indemnity and estimated. Should "net of recoveries" include estimated recoveries?
6. **Underwriting year.** No explicit underwriting-year column; proposed derivation is the year of policy inception (`claim_policy.policy_effective_date` / `pas_policy.inception`). Confirm.
7. **Policy coverage of claims.** `eclipse_loss` covers 209 distinct policies and `pas_policy` / `claim_policy` 219 (policy years run to 2026, claims to 2025). Session 22 should prove the claim-to-policy join and quantify nil-claim policies.
