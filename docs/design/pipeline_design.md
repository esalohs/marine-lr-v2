# Pipeline Design — marine_lr_v2 (marine_cargo_loss_ratio)

Written by session 23 (wave d3, job run 722153674521064). Gate 1 round 1 proposal: nothing is built until `reviews/gate1-design/round-1/questions.yaml` is signed off. Read-only SQL on serverless; only counts and totals are recorded.

Request: marine cargo loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD; general average claims tracked separately.

Destination (from `docs/plans/de_sources.json`): catalog `crb_we_marine_uat`; transform schema `dev_ethan_lee_transform_v2`; published schema `dev_ethan_lee_published_v2`. Pipeline bundle: `data-pipelines/` (runtime target `de_pipeline`). Below, `${transform}` and `${published}` stand for those schemas.

Inputs: the 7 tables recommended `include` in `docs/scope/proposed_scope.md`; joins from `docs/data_profiles/joins.json` (session 04; no cross-system joins in `docs/joins/joins.json`, session 22); control `client_incurred_claims` (session 21). Pinned decisions: none.

## Design principles

* **Published claim model first.** Claim amounts come from `published.loss_claims_financial_detail` (current valuation, native currency). It reproduces the authoritative control exactly (see Controls). `raw.eclipse_loss` is used only for attributes the published layer drops (loss location label, general average text), aggregated to one row per broker claim number before any join.
* **Never join on `client_party.global_party_id`** (join `eclipse_loss_to_client_party` failed: 47 distinct over 48 rows, doubles 342 Eclipse rows). The client is `loss_claims.client_party_id = client_party.party_id`.
* **Aggregate before joining up.** Financial detail has up to 4 rows per claim; sum to (claim, currency) before joining claim to policy. Count policies from the policy register (10 nil-claim policies, 5,000,000 USD premium).
* **Quarantine, not silent drops.** Rows failing a `drop` expectation are written to `<table>_quarantine` in `${transform}` with `_dq_rule` and `_dq_loaded_at`. With today's data every `drop` rule passes except the 4 Eclipse claims (82 movement rows) that have no published claim.
* Items marked **(Gate 1)** depend on an answer in the round-1 answer sheet; the recommended option is what is designed here.

## Transform tables (`${transform}`)

### transform.policy

* Sources: `crb_we_di_uat.raw.pas_policy` joined 1:1 to `crb_we_di_uat.published.claim_policy` on `claim_policy.pas_policy_id = pas_policy.policy_id` (join `claim_policy_to_pas_policy`: 219/219 matched, 0 orphans).
* Grain: one row per policy. Key: `policy_id` (also carries `claim_policy_id`, `policy_number`).
* Columns: `policy_id`, `claim_policy_id`, `policy_number`, `inception_date`, `expiration_date`, `underwriting_year` = `year(inception)` **(Gate 1: `underwriting_year_rule`)**, `gross_premium`, `premium_currency_code`, `hereto_share_pct`, `risk_covered`.
* Cleaning: trim `policy_number`; cast dates; no dedup needed (key unique on both sides). `insured_name` / `client_name` are not carried (the client comes from the claim; names stay in the source).
* Expectations:

| name | condition | action |
|---|---|---|
| policy_id_not_null | `policy_id IS NOT NULL` | fail |
| policy_in_register | `claim_policy_id IS NOT NULL` (left join to claim_policy matched) | drop |
| premium_non_negative | `gross_premium >= 0` | drop |
| premium_currency_present | `premium_currency_code IS NOT NULL` | drop |
| dates_ordered | `inception_date <= expiration_date` | drop |
| uw_year_matches_register | `year(claim_policy.policy_effective_date) = year(inception)` | warn |

* Quarantine: `transform.policy_quarantine`. Expected rows today: 0 (219 of 219 pass; UW year equal on all 219).

### transform.client

* Source: `crb_we_di_uat.raw.client_party`.
* Grain: one row per party. Key: `party_id`.
* Columns: `party_id`, `party_name`, `global_party_id` (informational only, never a join key), `is_broker_office`.
* Cleaning: trim `party_name`. No dedup on `global_party_id` (1001 maps to 2 local parties; both are kept as separate clients, matching the control's local `client_id`).
* Expectations:

| name | condition | action |
|---|---|---|
| party_id_not_null | `party_id IS NOT NULL` | fail |
| party_name_present | `party_name IS NOT NULL AND trim(party_name) <> ''` | warn |

* Quarantine: `transform.client_quarantine` (no drop rules today; created for shape). Expected rows: 0.

### transform.eclipse_claim_attributes

* Source: `crb_we_di_uat.raw.eclipse_loss`, aggregated to one row per `BrokerClaimNumber` (4,553 movement rows -> 227 claim numbers).
* Grain: one row per broker claim number. Key: `broker_claim_number`.
* Columns: `broker_claim_number`, `loss_location_label` (most frequent `LocationName` for the claim), `has_general_average_text` = any movement with `lower(ClaimDescription) RLIKE 'general average'`, `movement_rows`.
* Matching: to `published.loss_claims` on `BrokerClaimNumber = broker_claim_number` (join `eclipse_loss_to_loss_claims`: 223 of 227 claim numbers matched; 82 rows / 4 claim numbers orphaned).
* Expectations:

| name | condition | action |
|---|---|---|
| claim_in_published_model | `broker_claim_number` exists in `published.loss_claims` | drop **(Gate 1: `eclipse_unmatched_claims`)** |
| one_location_per_claim | `count(DISTINCT LocationName) = 1` | warn (1 claim has 2 labels today; the label comes from `risk_location_id` instead, see transform.claim) |

* Quarantine: `transform.eclipse_claim_attributes_quarantine`. Expected rows today: 4 claim numbers (82 movement rows; EUR, GBP and USD; Open and Closed statuses; none carries general average text).

### transform.claim

* Sources: `crb_we_di_uat.published.loss_claims`, left-joined to `transform.eclipse_claim_attributes` on broker claim number.
* Grain: one row per claim. Key: `claim_id` (also `broker_claim_number`, unique).
* Columns: `claim_id`, `broker_claim_number`, `claim_policy_id`, `client_party_id`, `risk_location_id`, `conveyance` **(Gate 1: `conveyance_source`)** = location label per `risk_location_id` (2 values: `Canada to Finland`, 111 claims; `Fictional Harbour Terminal`, 112 claims; label taken from the Eclipse location of the claims on that `risk_location_id`), `claim_status_code`, `accident_date`, `accident_year`, `close_date`, `is_general_average` **(Gate 1: `general_average_rule`)** = `lower(loss_claims.description) RLIKE 'general average' OR eclipse has_general_average_text` (1 claim today; both sources agree).
* Cleaning: `claim_status_code` kept as `Open` / `Closed`. `claimant_name`, `litigation_description`, `error_details` (always null) and single-valued columns (`lob_id`, `coverage_type`, `cause_of_loss_code`, `claim_scope_code`) are not carried. Free-text `description` is used only for the flag, not carried.
* Matching: `claim_policy_id` to `transform.policy` (join `loss_claims_to_claim_policy`: 0 orphans of 223); `client_party_id` to `transform.client.party_id` (join `loss_claims_to_client_party`: 0 orphans of 223).
* Expectations:

| name | condition | action |
|---|---|---|
| claim_id_not_null | `claim_id IS NOT NULL` | fail |
| claim_has_policy | `claim_policy_id` exists in `transform.policy` | drop |
| claim_has_client | `client_party_id` exists in `transform.client` | drop |
| client_not_broker_office | client `is_broker_office = false` | warn |
| close_date_matches_status | `(claim_status_code = 'Open') = (close_date IS NULL)` | warn |

* Quarantine: `transform.claim_quarantine`. Expected rows today: 0 (223 pass; no claim is booked to a broker office; the 2 Open claims are the 2 without a close date).

### transform.claim_financial

* Source: `crb_we_di_uat.published.loss_claims_financial_detail` where `is_current`.
* Grain: one row per claim and currency at the valuation date. Key: (`claim_id`, `currency_code`, `valued_as_of`). 447 detail rows -> 224 rows (1 claim is split across 2 currencies).
* Dedup and aggregation: sum the participation rows per key. Measures (native currency): `incurred_total`, `paid_total`, `outstanding_total`, `recovered_total`, plus the `*_claim` and `*_expense` components; `incurred_net` = `incurred_total - recovered_total` **(Gate 1: `recoveries_basis`)**. `*_medical` (always 0) not carried.
* Matching: `claim_id` to `transform.claim` (join `financial_detail_to_loss_claims`: 0 orphans).
* Expectations:

| name | condition | action |
|---|---|---|
| amounts_not_null | incurred, paid, outstanding, recovered totals not null | drop |
| incurred_equals_paid_plus_outstanding | `abs(incurred_total - (paid_total + outstanding_total)) <= 0.01` | drop |
| incurred_equals_components | `abs(incurred_total - (incurred_claim + incurred_expense)) <= 0.01` | warn |
| non_negative_amounts | totals `>= 0` | warn |
| claim_exists | `claim_id` exists in `transform.claim` | drop |
| currency_has_fx | an fx rate exists in `transform.fx_rate` for `currency_code` on or before `valued_as_of` | drop |

* Quarantine: `transform.claim_financial_quarantine`. Expected rows today: 0 (all 447 detail rows pass the equality and sign checks).

### transform.fx_rate

* Source: `crb_we_di_uat.raw.fx_rates` filtered to the chosen rate type **(Gate 1: `fx_rate_type`, recommended `ECLIPSE`)**.
* Grain: one row per currency and effective date. Key: (`currency_code`, `effective_date`).
* Columns: `currency_code`, `rate_type`, `effective_date`, `rate_to_usd`.
* Expectations:

| name | condition | action |
|---|---|---|
| rate_positive | `rate_to_usd > 0` | drop |
| usd_is_one | `currency_code <> 'USD' OR rate_to_usd = 1` | warn |
| key_unique | one row per (`currency_code`, `rate_type`, `effective_date`) | fail |

* Quarantine: `transform.fx_rate_quarantine`. Expected rows: 0. Note: ECLIPSE rates end 2026-11-30, so the as-of lookup for the 2026-12-10 valuation uses the 2026-11-30 rate (EUR 1.09, GBP 1.27).

## Published tables (`${published}`)

### published.dim_policy

* Grain: one row per policy (219, including 10 nil-claim policies). Key: `policy_id`.
* Dimensions: `policy_number`, `underwriting_year`, `inception_date`, `expiration_date`, `risk_covered`, `premium_currency_code`.
* Measures: `gross_premium` (native), `gross_premium_usd` (premium currency is USD on 219 of 219; converted with the same fx rule), `hereto_share_pct`.
* Fed by: `transform.policy`, `transform.fx_rate`.

### published.dim_client

* Grain: one row per party (48). Key: `party_id` (= the control's `client_id`).
* Dimensions: `party_name`, `is_broker_office`, `global_party_id` (informational).
* Fed by: `transform.client`.

### published.fact_claim_financial

* Grain: one row per claim and claim currency at the valuation date (224 rows). Key: (`claim_id`, `currency_code`, `valued_as_of`).
* Dimensions: `claim_id`, `broker_claim_number`, `policy_id`, `underwriting_year`, `client_party_id`, `conveyance`, `risk_location_id`, `claim_status_code`, `accident_year`, `is_general_average`, `currency_code`, `valued_as_of`, `fx_rate_type`, `fx_rate_date`.
* Measures, original currency: `incurred_gross`, `paid`, `outstanding`, `recovered`, `incurred_net`. Measures, USD: the same five `_usd`, each = native amount x `rate_to_usd` of the latest rate on or before `valued_as_of` **(Gate 1: `fx_conversion_date`)**.
* Fed by: `transform.claim_financial`, `transform.claim`, `transform.policy`, `transform.fx_rate`.

### published.fact_policy_loss_ratio

* Grain: one row per policy (219). Key: `policy_id`. Nil-claim policies carry 0 claim amounts so premium is never lost from the denominator.
* Dimensions: `underwriting_year`, `policy_number`, `client_party_id` = the client of the policy's claims (each of the 209 policies with claims has exactly one client). The 10 nil-claim policies (5,000,000.00 USD premium) have no client in any included table: `client_party_id` is null for them and they show as `Unassigned` in loss ratio by client **(Gate 1: `nil_claim_policy_client`)**.
* Measures (USD): `gross_premium_usd`, `incurred_gross_usd`, `incurred_net_usd`, `paid_usd`, `outstanding_usd`, `incurred_general_average_usd`, `incurred_excl_general_average_usd`, `claim_count`; ratios are computed by the metric views, not stored.
* Original-currency loss ratio: premium is USD only, so an original-currency ratio is only meaningful for USD claims **(Gate 1: `original_currency_loss_ratio`)**.
* Fed by: `published.dim_policy`, `published.fact_claim_financial`.

Check against the upstream report table (reference only, excluded from scope): USD incurred by underwriting year with the ECLIPSE rate at the valuation date equals `crb_we_di_uat.published.claims_stats_policy_summary.incurred_usd` in every year (total 25,233,969.99; premium 136,000,000.00; gross loss ratio 18.55%).

| underwriting_year | policies | premium_usd | incurred_usd (design) | incurred_usd (claims_stats_policy_summary) | loss_ratio |
|---|---|---|---|---|---|
| 2021 | 42 | 45,500,000.00 | 21,085,658.35 | 21,085,658.35 | 0.4634 |
| 2022 | 43 | 22,000,000.00 | 770,771.35 | 770,771.35 | 0.0350 |
| 2023 | 44 | 22,500,000.00 | 1,057,959.44 | 1,057,959.44 | 0.0470 |
| 2024 | 44 | 22,500,000.00 | 1,468,494.77 | 1,468,494.77 | 0.0653 |
| 2025 | 44 | 22,500,000.00 | 851,086.08 | 851,086.08 | 0.0378 |
| 2026 | 2 | 1,000,000.00 | 0.00 | 0.00 | 0.0000 |
| total | 219 | 136,000,000.00 | 25,233,969.99 | 25,233,969.99 | 0.1855 |

## Controls

### client_incurred_claims (authoritative)

* Control: `/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/` (csv, 220 rows, as of 2026-12-10), keys (`client_id`, `underwriting_year`, `currency_code`), measures `incurred`, `paid`, `outstanding`, native currency, tolerance relative 0.001 / absolute 1.0.
* Rule that reproduces it: `transform.claim_financial` (current valuation) -> `transform.claim` -> `transform.policy`; `client_id = claim.client_party_id`, `underwriting_year = policy.underwriting_year` (year of inception), `currency_code = claim_financial.currency_code`; sum `incurred_total`, `paid_total`, `outstanding_total`. No FX, no broker-office filter (no claim is booked to a broker office), no Eclipse rows.
* Test result (full outer join on the 3 keys; out of tolerance = difference above max(1.0, 0.001 x control value) on any measure):

| currency_code | keys | control only | source only | out of tolerance | control incurred | design incurred | control paid | design paid | control outstanding | design outstanding |
|---|---|---|---|---|---|---|---|---|---|---|
| EUR | 63 | 0 | 0 | 0 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 0.00 | 0.00 |
| GBP | 77 | 0 | 0 | 0 | 1,683,995.00 | 1,683,995.00 | 1,663,995.00 | 1,663,995.00 | 20,000.00 | 20,000.00 |
| USD | 80 | 0 | 0 | 0 | 21,759,473.00 | 21,759,473.00 | 21,709,473.00 | 21,709,473.00 | 50,000.00 | 50,000.00 |
| total | 220 | 0 | 0 | 0 | | | | | | |

* Within tolerance: **yes**, exactly (maximum absolute difference 0.00 on every key). The 13 extra source keys session 21 saw came from the Eclipse path (`global_party_id` fan-out and the 4 unpublished claims); the published path has none.
* Session 26 (Gate 2) re-runs this against `published.fact_claim_financial` once built.

Query used:

```sql
WITH ctl AS (
  SELECT client_id, underwriting_year, currency_code, incurred, paid, outstanding
  FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/',
                  format => 'csv', header => true, inferSchema => true)),
src AS (
  SELECT lc.client_party_id client_id, year(cp.policy_effective_date) underwriting_year, f.currency_code,
         sum(f.incurred_total) incurred, sum(f.paid_total) paid, sum(f.outstanding_total) outstanding
  FROM crb_we_di_uat.published.loss_claims_financial_detail f
  JOIN crb_we_di_uat.published.loss_claims lc ON f.claim_id = lc.claim_id
  JOIN crb_we_di_uat.published.claim_policy cp ON lc.claim_policy_id = cp.claim_policy_id
  WHERE f.is_current
  GROUP BY ALL)
SELECT coalesce(c.currency_code, s.currency_code) ccy, count(*) keys,
       count_if(c.incurred IS NULL) source_only, count_if(s.incurred IS NULL) control_only,
       count_if(abs(c.incurred - s.incurred) > greatest(1.0, 0.001 * abs(c.incurred))
             OR abs(c.paid - s.paid) > greatest(1.0, 0.001 * abs(c.paid))
             OR abs(c.outstanding - s.outstanding) > greatest(1.0, 0.001 * abs(c.outstanding))) out_of_tolerance,
       sum(c.incurred), sum(s.incurred), sum(c.paid), sum(s.paid), sum(c.outstanding), sum(s.outstanding)
FROM ctl c FULL OUTER JOIN src s
  ON c.client_id = s.client_id AND c.underwriting_year = s.underwriting_year AND c.currency_code = s.currency_code
GROUP BY 1;
```

## Open choices (answered at Gate 1)

See `reviews/gate1-design/round-1/README.md` for the evidence and `questions.yaml` for the answer sheet: table scope, Eclipse unmatched claims, failed join, conveyance, general average, recoveries, premium basis, original-currency loss ratio, FX rate type and date, underwriting year, nil-claim policy client, and the data gaps (conveyance, premium basis).
