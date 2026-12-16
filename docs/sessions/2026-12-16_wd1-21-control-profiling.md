# Session 21 (wave d1) — Reconciliation control profiling

Run 722153674521064, job 622301735375313, continuation 0. Mode `edit` with `allow_execute`. Workflow `hybrid`; Git folder on `genie-build-marine_lr_v2` (`.git/HEAD`). No Git commands run. Read-only SQL on serverless (`read_files` on the control volume, `SELECT` on `crb_we_di_uat.raw` / `published`).

## Work

One declared control: `client_incurred_claims` (authoritative, csv, tolerance relative 0.001 / absolute 1.0, native currency, as_of 2026-12-10).

* 1 file, 220 rows, 0 rescued rows. All declared keys and measures present (no data gap).
* Key (`client_id`, `underwriting_year`, `currency_code`) unique, no nulls. 43 clients, years 2021-2025, currencies EUR/GBP/USD.
* Measures: no nulls, no negatives, `incurred = paid + outstanding` on every row. Totals by currency and by `client_id` recorded.
* `as_of_date` single value 2026-12-10 = declared `as_of`.

## Key mapping findings

* `client_id` is the local party id: `raw.client_party.party_id` and `published.loss_claims.client_party_id` match 43/43. `eclipse_loss.GlobalClientId` matches directly only 40/43; mapping via `client_party.global_party_id` gives 220/220 on the full composite key.
* `underwriting_year` = year of policy inception (exact year match; inferred, needs confirmation).
* `loss_claims` + `claim_policy` (client, year): 209/209.
* Fan-out: `global_party_id` 1001 maps to 2 party ids; joining Eclipse on the global id doubles 342 rows (4,553 -> 4,895). Design must resolve this.
* 13 source (client, year, currency) keys have no control row.

## Files

* `docs/reconciliation/controls/client_incurred_claims.md` (created)
* `docs/reconciliation/controls/README.md` (created)

## Checks

* One profile per declared control: pass
* Each declared key and measure exists (or gap noted): pass (all exist)
* Each key mapping has a match rate and SQL: pass
* No row-level client values beyond totals and counts: pass (per-client and per-currency totals only)
* Written per-client totals re-checked against a fresh query (43/43 rows equal; total 24,668,994): pass

## Requests

* Session 23 (design, via plan): resolve the global party id 1001 fan-out, choose the source for reproducing the control (Eclipse vs published claims model), confirm underwriting_year rule. Session 22: prove currency on the `loss_claims_financial_detail` path.
