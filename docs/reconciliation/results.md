# Reconciliation results — marine_lr_v2

Written by session 26 (wave d7, job run 247035117893071) on 2026-12-16. Read-only SQL on serverless against the tables refreshed by pipeline update `030c6c70-6ac7-4d92-9e87-8c4b3b39c5e3` (session 25). These are build checks on development data, not client results. Only counts and totals are recorded.

Published schema: `crb_we_marine_uat.dev_ethan_lee_published_v2`. Transform schema: `crb_we_marine_uat.dev_ethan_lee_transform_v2`.

Match rule (plan 26): a key matches when every measure differs by no more than `max(absolute, relative x |control value|)`. Compared in the control's currency (native; no FX).

## Summary

| Control | Authority | Keys (control / published) | Matched | Mismatched | Control only | Published only | Within tolerance |
|---|---|---|---|---|---|---|---|
| client_incurred_claims | authoritative | 220 / 220 | 220 | 0 | 0 | 0 | yes (max abs diff 0.00) |

Mismatch groups: none. See [mismatches/client_incurred_claims.md](mismatches/client_incurred_claims.md) for the residual checks (quarantined rows, expectation warnings, timing).

## client_incurred_claims

* Control: `/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/` (csv, 220 rows, 220 distinct keys, `as_of_date` 2026-12-10 on every row).
* Keys: `client_id` = `fact_claim_financial.client_party_id`, `underwriting_year` = `fact_claim_financial.underwriting_year` (year of policy inception, Gate 1 `underwriting_year_rule`), `currency_code` = `fact_claim_financial.currency_code`.
* Measures: `incurred` = sum `incurred_gross`, `paid` = sum `paid`, `outstanding` = sum `outstanding` (native currency).
* Tolerance: relative 0.001, absolute 1.0.
* Published side: 224 rows of `fact_claim_financial` (223 claims; 1 claim in 2 currencies), all `valued_as_of` = 2026-12-10 (equal to the control's `as_of`), aggregated to 220 keys. No null key values (client, year, currency: 0 / 0 / 0).

### By currency

| currency_code | keys | matched | mismatched (incurred / paid / outstanding) | control only | published only | control incurred | published incurred | control paid | published paid | control outstanding | published outstanding |
|---|---|---|---|---|---|---|---|---|---|---|---|
| EUR | 63 | 63 | 0 / 0 / 0 | 0 | 0 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 1,225,526.00 | 0.00 | 0.00 |
| GBP | 77 | 77 | 0 / 0 / 0 | 0 | 0 | 1,683,995.00 | 1,683,995.00 | 1,663,995.00 | 1,663,995.00 | 20,000.00 | 20,000.00 |
| USD | 80 | 80 | 0 / 0 / 0 | 0 | 0 | 21,759,473.00 | 21,759,473.00 | 21,709,473.00 | 21,709,473.00 | 50,000.00 | 50,000.00 |
| total (raw, mixed currency) | 220 | 220 | 0 / 0 / 0 | 0 | 0 | 24,668,994.00 | 24,668,994.00 | 24,598,994.00 | 24,598,994.00 | 70,000.00 | 70,000.00 |

### By underwriting year

| underwriting_year | keys | matched | control incurred (raw) | published incurred (raw) |
|---|---|---|---|---|
| 2021 | 43 | 43 | 20,973,490.00 | 20,973,490.00 |
| 2022 | 43 | 43 | 662,563.00 | 662,563.00 |
| 2023 | 44 | 44 | 979,397.00 | 979,397.00 |
| 2024 | 45 | 45 | 1,265,432.00 | 1,265,432.00 |
| 2025 | 45 | 45 | 788,112.00 | 788,112.00 |

The 2 underwriting-year 2026 policies have no claims, so they have no key on either side.

### Cross-check (independent path)

The same comparison from the transform layer (`transform.claim_financial` -> `transform.claim` -> `transform.policy`, the rule in `docs/design/pipeline_design.md`) gives the same result: 220 keys, 0 control only, 0 source only, maximum absolute difference 0.00 on each of the three measures. The published fact therefore adds no rows and loses none relative to the transform layer for this control.

### SQL

```sql
-- Control
CREATE OR REPLACE TEMP VIEW ctl AS
SELECT client_id, underwriting_year, currency_code, incurred, paid, outstanding, as_of_date
FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/',
                format => 'csv', header => true, inferSchema => true);

-- Published side, aggregated to the control's keys
CREATE OR REPLACE TEMP VIEW src AS
SELECT client_party_id client_id, underwriting_year, currency_code,
       sum(incurred_gross) incurred, sum(paid) paid, sum(outstanding) outstanding, count(*) n_rows,
       min(valued_as_of) min_val, max(valued_as_of) max_val
FROM crb_we_marine_uat.dev_ethan_lee_published_v2.fact_claim_financial
GROUP BY ALL;

-- Key-level comparison
CREATE OR REPLACE TEMP VIEW recon AS
SELECT coalesce(c.client_id, s.client_id) client_id,
       coalesce(c.underwriting_year, s.underwriting_year) underwriting_year,
       coalesce(c.currency_code, s.currency_code) currency_code,
       c.incurred c_inc, s.incurred s_inc, c.paid c_paid, s.paid s_paid, c.outstanding c_os, s.outstanding s_os,
       CASE WHEN c.client_id IS NULL THEN 'published_only'
            WHEN s.client_id IS NULL THEN 'control_only'
            WHEN abs(c.incurred - s.incurred) > greatest(1.0, 0.001 * abs(c.incurred))
              OR abs(c.paid - s.paid) > greatest(1.0, 0.001 * abs(c.paid))
              OR abs(c.outstanding - s.outstanding) > greatest(1.0, 0.001 * abs(c.outstanding)) THEN 'mismatched'
            ELSE 'matched' END status,
       abs(c.incurred - s.incurred) > greatest(1.0, 0.001 * abs(c.incurred)) inc_bad,
       abs(c.paid - s.paid) > greatest(1.0, 0.001 * abs(c.paid)) paid_bad,
       abs(c.outstanding - s.outstanding) > greatest(1.0, 0.001 * abs(c.outstanding)) os_bad,
       greatest(abs(c.incurred - s.incurred), abs(c.paid - s.paid), abs(c.outstanding - s.outstanding)) max_abs_diff
FROM ctl c FULL OUTER JOIN src s
  ON c.client_id = s.client_id AND c.underwriting_year = s.underwriting_year AND c.currency_code = s.currency_code;

-- Summary by currency
SELECT currency_code, count(*) keys, count_if(status = 'matched') matched, count_if(status = 'mismatched') mismatched,
       count_if(inc_bad) inc_bad, count_if(paid_bad) paid_bad, count_if(os_bad) os_bad,
       count_if(status = 'control_only') control_only, count_if(status = 'published_only') published_only,
       sum(c_inc), sum(s_inc), sum(c_paid), sum(s_paid), sum(c_os), sum(s_os), max(max_abs_diff) max_diff
FROM recon GROUP BY ROLLUP(currency_code) ORDER BY currency_code NULLS LAST;

-- Summary by underwriting year
SELECT underwriting_year, count(*) keys, count_if(status = 'matched') matched, sum(c_inc), sum(s_inc)
FROM recon GROUP BY 1 ORDER BY 1;

-- Cross-check from the transform layer
WITH s AS (
  SELECT c.client_party_id client_id, p.underwriting_year, f.currency_code,
         sum(f.incurred_total) i, sum(f.paid_total) pd, sum(f.outstanding_total) o
  FROM crb_we_marine_uat.dev_ethan_lee_transform_v2.claim_financial f
  JOIN crb_we_marine_uat.dev_ethan_lee_transform_v2.claim c ON f.claim_id = c.claim_id
  JOIN crb_we_marine_uat.dev_ethan_lee_transform_v2.policy p ON c.claim_policy_id = p.claim_policy_id
  GROUP BY ALL)
SELECT count(*) keys, count_if(ctl.client_id IS NULL) src_only, count_if(s.client_id IS NULL) ctl_only,
       max(abs(ctl.incurred - s.i)), max(abs(ctl.paid - s.pd)), max(abs(ctl.outstanding - s.o))
FROM ctl FULL OUTER JOIN s
  ON ctl.client_id = s.client_id AND ctl.underwriting_year = s.underwriting_year AND ctl.currency_code = s.currency_code;
```

## Expectation rejections vs the design

From `data-pipelines/RUN_NOTES.md` (last full evaluation, update `ee45a6a1`) and the quarantine tables now:

| dataset | expectation | action | design expected | actual | above design? |
|---|---|---|---|---|---|
| eclipse_claim_attributes | claim_in_published_model | drop | 4 claim numbers (82 movement rows) | 4 claim numbers (82 movement rows) in `eclipse_claim_attributes_quarantine` | no |
| eclipse_claim_attributes | one_location_per_claim | warn | 1 claim | 1 | no |
| every other expectation | | | 0 | 0 (all other quarantine tables have 0 rows) | no |

No rejection is above the design's expectation, so Gate 2 round 1 has no expectation finding.
