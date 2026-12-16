# Control profile: client_incurred_claims

Written by session 21 (wave d1, job run 722153674521064). Read-only: `read_files` on the volume and `SELECT` on source tables. Only counts and totals are recorded here, no row-level values.

## Declaration (from `docs/plans/de_sources.json`)

| Field | Value |
|---|---|
| path | `/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/` |
| format | csv (header row) |
| authority | **authoritative** (ground truth for Gate 2 reconciliation) |
| keys | `client_id`, `underwriting_year`, `currency_code` |
| measures | `incurred`, `paid`, `outstanding` |
| currency | native (original currency, not converted) |
| as_of | 2026-12-10 |
| tolerance | relative 0.001, absolute 1.0 |

## Structure

* Files: 1 (`client_incurred_claims_2026-12-10.csv`). Rows: 220. `_rescued_data` rows: 0 (every row parsed against the inferred schema).
* Columns (inferred types): `client_id` int, `underwriting_year` int, `currency_code` string, `incurred` double, `paid` double, `outstanding` double, `as_of_date` date.
* All 3 declared keys and all 3 declared measures exist in the file. No data gap.

## Keys

| Check | Result |
|---|---|
| Nulls in `client_id` / `underwriting_year` / `currency_code` | 0 / 0 / 0 |
| Distinct (`client_id`, `underwriting_year`, `currency_code`) | 220 of 220 rows: the declared key is **unique** (one row per key) |
| Distinct `client_id` | 43 (integers, 1 to 4 digits; range 1 to 2039) |
| `underwriting_year` range | 2021 to 2025 (rows per year: 43, 43, 44, 45, 45) |
| `currency_code` values | EUR (63 rows), GBP (77), USD (80) |

## Measures

No nulls in any measure. No negative values. `incurred = paid + outstanding` on every row (0 rows differ by more than 0.01). 1 row has `incurred` = 0.

Totals by currency (native amounts; do not add across currencies except as a raw check):

| currency_code | rows | incurred | paid | outstanding |
|---|---|---|---|---|
| EUR | 63 | 1,225,526.00 | 1,225,526.00 | 0.00 |
| GBP | 77 | 1,683,995.00 | 1,663,995.00 | 20,000.00 |
| USD | 80 | 21,759,473.00 | 21,709,473.00 | 50,000.00 |
| (raw sum, mixed currency) | 220 | 24,668,994.00 | 24,598,994.00 | 70,000.00 |

Totals by the first key (`client_id`, all currencies summed natively, as a profile check only):

| client_id | rows | incurred | paid | outstanding |
|---|---|---|---|---|
| 1 | 13 | 21,238,230 | 21,188,230 | 50,000 |
| 2 | 6 | 437,630 | 417,630 | 20,000 |
| 4 | 1 | 0 | 0 | 0 |
| 2000 | 5 | 122,184 | 122,184 | 0 |
| 2001 | 5 | 139,437 | 139,437 | 0 |
| 2002 | 5 | 38,279 | 38,279 | 0 |
| 2003 | 5 | 40,379 | 40,379 | 0 |
| 2004 | 5 | 87,549 | 87,549 | 0 |
| 2005 | 5 | 63,225 | 63,225 | 0 |
| 2006 | 5 | 92,451 | 92,451 | 0 |
| 2007 | 5 | 86,882 | 86,882 | 0 |
| 2008 | 5 | 36,360 | 36,360 | 0 |
| 2009 | 5 | 97,509 | 97,509 | 0 |
| 2010 | 5 | 22,693 | 22,693 | 0 |
| 2011 | 5 | 23,573 | 23,573 | 0 |
| 2012 | 5 | 112,948 | 112,948 | 0 |
| 2013 | 5 | 201,898 | 201,898 | 0 |
| 2014 | 5 | 101,538 | 101,538 | 0 |
| 2015 | 5 | 136,356 | 136,356 | 0 |
| 2016 | 5 | 76,207 | 76,207 | 0 |
| 2017 | 5 | 120,341 | 120,341 | 0 |
| 2018 | 5 | 25,198 | 25,198 | 0 |
| 2019 | 5 | 64,403 | 64,403 | 0 |
| 2020 | 5 | 44,783 | 44,783 | 0 |
| 2021 | 5 | 31,356 | 31,356 | 0 |
| 2022 | 5 | 55,234 | 55,234 | 0 |
| 2023 | 5 | 84,611 | 84,611 | 0 |
| 2024 | 5 | 80,514 | 80,514 | 0 |
| 2025 | 5 | 35,177 | 35,177 | 0 |
| 2026 | 5 | 41,589 | 41,589 | 0 |
| 2027 | 5 | 34,174 | 34,174 | 0 |
| 2028 | 5 | 40,470 | 40,470 | 0 |
| 2029 | 5 | 26,149 | 26,149 | 0 |
| 2030 | 5 | 45,117 | 45,117 | 0 |
| 2031 | 5 | 76,402 | 76,402 | 0 |
| 2032 | 5 | 60,001 | 60,001 | 0 |
| 2033 | 5 | 78,290 | 78,290 | 0 |
| 2034 | 5 | 138,285 | 138,285 | 0 |
| 2035 | 5 | 101,632 | 101,632 | 0 |
| 2036 | 5 | 57,497 | 57,497 | 0 |
| 2037 | 5 | 123,956 | 123,956 | 0 |
| 2038 | 5 | 89,404 | 89,404 | 0 |
| 2039 | 5 | 59,083 | 59,083 | 0 |

Client 1 carries 86% of incurred (raw sum) and all of the outstanding except client 2's 20,000.

## Date range vs as_of

`as_of_date`: min = max = 2026-12-10, equal to the declared `as_of`. The control has no transaction or valuation date per row; the pipeline must pick a source valuation (e.g. `loss_claims_financial_detail.valued_as_of`, `eclipse_loss.MovementDate`) at or before 2026-12-10 when reproducing it.

## Key mapping to source identifiers

The control's `client_id` is the **local** party id (`raw.client_party.party_id`), not Eclipse's global client id. `underwriting_year` has no source column; it is the year of policy inception. `currency_code` matches source currency codes directly.

| Control key | Source table.column | Match rate | Notes |
|---|---|---|---|
| `client_id` | `crb_we_di_uat.raw.client_party.party_id` | 43/43 = 1.0000 | 48 distinct source party ids (5 not in control) |
| `client_id` | `crb_we_di_uat.published.loss_claims.client_party_id` | 43/43 = 1.0000 | 43 distinct source values |
| `client_id` | `crb_we_di_uat.raw.eclipse_loss.GlobalClientId` (direct) | 40/43 = 0.9302 | Wrong identifier: 3 control clients unmatched, 3 Eclipse ids not in control. Map through `client_party.global_party_id` instead |
| `client_id` | `crb_we_di_uat.raw.client_party.global_party_id` (direct) | 40/43 = 0.9302 | Same: global id, not the control's key |
| `underwriting_year` | `year(crb_we_di_uat.raw.eclipse_loss.PolicyInception)` | years 2021-2025 in both | Control years equal source years exactly |
| `currency_code` | `eclipse_loss.CurrencyCode`, `loss_claims_financial_detail.currency_code`, `fx_rates.currency_code` | {EUR, GBP, USD} in each | `raw.pas_policy.currency_code` has USD only (policy currency, not claim currency) |
| (`client_id`, `underwriting_year`, `currency_code`) | Eclipse via `client_party` (SQL 4) | 220/220 = 1.0000 | Source has 233 distinct keys: 13 key combinations exist in source but not in the control |
| (`client_id`, `underwriting_year`) | `loss_claims` + `claim_policy` year(`policy_effective_date`) (SQL 5) | 209/209 = 1.0000 | 209 distinct pairs on both sides |

**Fan-out risk (for design, session 23):** `client_party.global_party_id` is not unique: 48 rows, 47 distinct; `global_party_id` 1001 maps to 2 party ids. Joining `eclipse_loss` (4,553 rows) to `client_party` on the global id gives 4,895 rows: the 342 Eclipse rows on global id 1001 are doubled. The pipeline needs a rule that picks one party id per Eclipse row (or splits it) before reconciling, or the control for those clients will not reproduce.

### SQL used

```sql
-- 0. Control as a view
CREATE OR REPLACE TEMP VIEW ctl AS
SELECT *, _metadata.file_name AS fn
FROM read_files('/Volumes/crb_we_marine_uat/controls/reconciliation/claims/incurred_by_client/',
                format => 'csv', header => true, inferSchema => true);

-- 1. Single-key match rate (repeated for each candidate table/column)
WITH k AS (SELECT DISTINCT client_id FROM ctl),
     s AS (SELECT DISTINCT CAST(party_id AS BIGINT) v FROM crb_we_di_uat.raw.client_party)
SELECT (SELECT count(*) FROM k) ctl_keys, count(s.v) matched,
       round(count(s.v) / (SELECT count(*) FROM k), 4) match_rate,
       (SELECT count(*) FROM s) src_distinct
FROM k LEFT JOIN s ON k.client_id = s.v;

-- 2. Currency values per source
SELECT array_sort(collect_set(CurrencyCode)) FROM crb_we_di_uat.raw.eclipse_loss;

-- 3. Composite key, Eclipse direct on GlobalClientId (0.9091, rejected)
WITH k AS (SELECT DISTINCT client_id, underwriting_year, currency_code FROM ctl),
     s AS (SELECT DISTINCT CAST(GlobalClientId AS BIGINT) c, year(PolicyInception) y, CurrencyCode ccy
           FROM crb_we_di_uat.raw.eclipse_loss)
SELECT count(*) ctl_keys, count(s.c) matched, round(count(s.c) / count(*), 4) rate
FROM k LEFT JOIN s ON k.client_id = s.c AND k.underwriting_year = s.y AND k.currency_code = s.ccy;

-- 4. Composite key, Eclipse mapped through client_party (1.0000)
WITH k AS (SELECT DISTINCT client_id, underwriting_year, currency_code FROM ctl),
     s AS (SELECT DISTINCT cp.party_id c, year(e.PolicyInception) y, e.CurrencyCode ccy
           FROM crb_we_di_uat.raw.eclipse_loss e
           JOIN crb_we_di_uat.raw.client_party cp ON CAST(e.GlobalClientId AS BIGINT) = cp.global_party_id)
SELECT count(*) ctl_keys, count(s.c) matched, round(count(s.c) / count(*), 4) rate,
       (SELECT count(*) FROM s) src_keys
FROM k LEFT JOIN s ON k.client_id = s.c AND k.underwriting_year = s.y AND k.currency_code = s.ccy;

-- 5. Client + year, published loss_claims via claim_policy (1.0000)
WITH k AS (SELECT DISTINCT client_id, underwriting_year FROM ctl),
     s AS (SELECT DISTINCT lc.client_party_id c, year(p.policy_effective_date) y
           FROM crb_we_di_uat.published.loss_claims lc
           JOIN crb_we_di_uat.published.claim_policy p ON lc.claim_policy_id = p.claim_policy_id)
SELECT count(*) ctl_keys, count(s.c) matched, round(count(s.c) / count(*), 4) rate,
       (SELECT count(*) FROM s) src_keys
FROM k LEFT JOIN s ON k.client_id = s.c AND k.underwriting_year = s.y;

-- 6. Fan-out check on the global id
SELECT global_party_id, count(*) FROM crb_we_di_uat.raw.client_party GROUP BY 1 HAVING count(*) > 1;
SELECT count(*) FROM crb_we_di_uat.raw.eclipse_loss e
LEFT JOIN crb_we_di_uat.raw.client_party cp ON CAST(e.GlobalClientId AS BIGINT) = cp.global_party_id;
```

## Open points for Gate 1

* Which source the control reproduces from: Eclipse (`raw.eclipse_loss`, full composite key at 1.0) or the published claims model (`loss_claims` + `loss_claims_financial_detail`; client + year at 1.0, currency to be proved by session 22). The measures were not compared to source here; that is reconciliation (session 26).
* Rule for global party id 1001 (two local party ids).
* `underwriting_year` = year of policy inception is inferred from the exact year match, not documented; confirm with the owner.
* 13 source (client, year, currency) keys have no control row: confirm they are expected to be zero or out of the control's scope.
