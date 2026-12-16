# Session 20 (wave d1): Source inventory and scope proposal

Job run 722153674521064, continuation 0. Mode `edit` with `allow_execute`. Branch `genie-build-marine_lr_v2` (Git folder checked read-only, on branch). No Git commands run.

## What was done

* Read the manifest session, plan `docs/plans/plans/20_source_scope.md`, `PROJECT_MEMORY.md`, `docs/plans/de_sources.json`, `project.yaml`, and the session 01 output `docs/inputs_report.md` (12 tables, all readable). `reviews/decisions.yaml` does not exist and `pinned_decisions` is empty, so no table was pinned.
* Profiled the 12 tables with read-only SQL on serverless: `information_schema.columns` / `tables` (column count, table type, `last_altered`), then aggregate queries per table: `COUNT(*)`, per-column distinct and null counts for candidate keys, `MIN`/`MAX` of date and timestamp columns, composite-key checks for tables with no single-column key, and group-by counts on low-cardinality categorical columns (claim type, currency, rate type, interest, kind). Name and description columns were only used in distinct counts and pattern-match counts; no row values recorded.
* Skipped 5 pipeline-internal `__materialization_*` tables in `crb_we_di_uat.published`.
* Wrote `docs/scope/proposed_scope.md`: one table for the single source system (Claims and policy sources), metadata detail, and 7 open questions.

## Result

* Include (7): `published.claim_policy`, `published.loss_claims`, `published.loss_claims_financial_detail`, `raw.pas_policy`, `raw.client_party`, `raw.fx_rates`, `raw.eclipse_loss`.
* Exclude (5): `published.claims_stats_claim_lines` and `published.claims_stats_policy_summary` (report-shaped duplicates; kept as cross-check references), `published.contract_check_results`, `published.test_results`, `published.report_parse_results` (upstream run evidence and cache).
* Key row counts: claim_policy 219, loss_claims 223, loss_claims_financial_detail 447, pas_policy 219, client_party 48, fx_rates 30,312, eclipse_loss 4,553.

## Findings for later sessions

* No conveyance (vessel / voyage) column anywhere; location fields have 2 distinct values. Open question for Gate 1.
* No general-average flag column; GA appears only in free text (14 `eclipse_loss` rows) and one `claims_stats_claim_lines` line with `interest = 'general average'`.
* Premium is `pas_policy.gross_premium`, all USD; no earned / adjusted / deposit split.
* `fx_rates` has 4 rate types (ECLIPSE, CLOSE, CRRNT, AVG); the upstream policy summary uses ECLIPSE.
* `eclipse_loss` covers 209 policies vs 219 in `pas_policy` (nil-claim policies); session 22 should prove the joins.

## Checks

* Every table in `docs/inputs_report.md` appears once with include/exclude and a reason: pass (12 of 12, re-read the written file).
* Row counts and keys come from queries run in this session: pass.
* No row-level values from sensitive columns: pass.

## Files

* `docs/scope/proposed_scope.md` (new)

## Requests

None.
