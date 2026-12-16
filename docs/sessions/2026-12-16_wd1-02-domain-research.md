# Session 02 (wave d1) — Domain research

Run 722153674521064, continuation 0. Mode `edit`. Workflow `hybrid`; Git folder on `genie-build-marine_lr_v2` (checked read-only via the Repos API). No Git commands run, no files deleted, no SQL writes.

## What was done
* Loaded the `ontology-domain-research` skill (user skill) and followed its budget and output contracts.
* Metadata only: one `information_schema.columns` query for the 12 expanded source tables (schemas `raw`, `published` of the source catalog in `de_sources.json`). No data scans.
* Web searches: **7 of 10** (terminology, loss ratio formulas, cargo benchmarks, regulatory context, general average, frequency/severity, currency conversion). Stop rule 2 met (each of 01-04 has 9+ cited sources; 22 glossary terms with sources).
* SDK installed from the released wheel `releases/0.1.4`; `__version__` = 0.1.4. Term files written in one call with `pages.write_terms`.

## Outputs
* `docs/research/01_terminology.md`, `02_kpi_definitions.md` (14 KPIs with formula, numerator, denominator, grain, period, source, candidate tables, proxy), `03_regulatory_context.md`, `04_benchmarks.md`, `05_domain_subdomain_proposal.md`.
* `docs/semantics/`: 22 term files (accident_year, average_claim_severity, claim_frequency, claim_status, conveyance, deposit_premium, earned_premium, general_average, incurred_loss, loss_ratio, net_loss_ratio, open_cover, outstanding_claim_reserve, paid_loss, paid_loss_ratio, paid_to_incurred_ratio, particular_average, recoveries, reporting_currency_conversion, subscription_line, underwriting_year, written_premium).

## Decisions and findings
* Subdomains proposed: `loss_ratio`, `claims`, `build_quality` (pipeline check / test / report-parse tables; likely excluded by session 20). Shared dimensions `raw.fx_rates`, `raw.client_party` (home `loss_ratio`). About 5 metric views, one agent expected.
* **Premium basis**: sources hold written gross premium only (no earned, deposit or adjusted premium), so all premium ratios are proxies on written premium (`Proxy:` lines in loss_ratio, net_loss_ratio, paid_loss_ratio).
* **General average**: no explicit GA column; GA identification deferred to EDA (`Values from EDA` on `ClaimType`, `cause_of_loss_code`, `kind`). Claim frequency is a claims-per-policy proxy.
* **Conveyance**: no vessel / voyage identifier in metadata; location text and `risk_location_id` are the only conveyance fields.
* Benchmarks: IUMI European cargo UW-year loss ratios (2021-2024) and 2025 regional values, global cargo premium, Lloyd's marine class results; frequency, severity, paid-to-incurred, net ratio and GA share are `not found`.
* Source data is synthetic per column comments (noted in 03).
* Table names in files are `<schema>.<table>` relative to the source catalog, to keep files free of workspace-specific identifiers.
* File name conflict: plan 02 names `01_terminology.md` and `04_benchmarks.md`; the skill names `01_domain_overview.md` and `04_industry_benchmarks.md`. Manifest scope is "Plan 02 as written", so the plan names were used. Later stages that look for the skill names should be pointed at these files.

## Checks
* Research docs 01-05 exist, each `## Sources` has https links (13, 11, 11, 9, 4): pass
* `parse_glossary('docs/semantics')` parses all 22 files: pass
* Each term file has the contract front matter keys, three sections and a `Source tables:` line: pass
* Proxy KPIs in 02 have `Proxy:` lines in their term files: pass
* 05 assigns all 12 source tables (10 to one subdomain, 2 shared with home): pass
* No workspace-specific identifiers (regex for catalog prefix, user name, host, ids, warehouse): pass
* Web searches <= 10 (7): pass

## Requests
* owner (normal): confirm premium basis (written gross premium, and whether `hereto_share_pct` is already applied), which recoveries count for "net", and the FX rate type / date rule for USD.
* session 04 / deep EDA (normal): report coded values of `ClaimType`, `cause_of_loss_code`, `kind`, `ParticipationType`, `rate_type`, claim status columns, to identify general average.
