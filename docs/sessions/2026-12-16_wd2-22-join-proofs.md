# Session 22 (wave d2): Cross-system join proofs

Job run 722153674521064, continuation 0. Mode `edit` with `allow_execute`. Workflow `hybrid`; Git folder checked read-only via the Repos API: on `genie-build-marine_lr_v2`. No Git commands run. SDK installed from the released wheel: `__version__` 0.1.4.

## Problem and decision

`project.yaml` `sources.systems` (and `docs/plans/de_sources.json`) declares one source system, `Claims and policy sources`, so all 7 included tables in `docs/scope/proposed_scope.md` share a system. There are no joins between included tables of different source systems. The SDK rule check rejects a `cross_system` join whose tables share a system, and those joins are session 04's (`within_system`). This session therefore writes an empty join set, not a duplicate of session 04's work.

## Work

* Read the manifest, plan 22, `PROJECT_MEMORY.md`, `de_sources.json`, `project.yaml`, `proposed_scope.md`, and the session 20 and 21 summaries plus the control profile.
* Checked the 7 included tables with read-only SQL: exact `COUNT(*)`, distinct key count and key null count on the full table. Every key is unique and non-null: claim_policy 219, loss_claims 223, loss_claims_financial_detail 447, pas_policy 219, client_party 48, fx_rates 30,312, eclipse_loss 4,553 (same as session 20).
* Wrote `docs/joins/join_proofs.md` (no cross-system joins, tables in scope, query, notes for Gate 1) and `docs/joins/joins.json` (7 tables, `joins: []`).

## Checks

* `joins.load("docs/joins/joins.json")`: pass (7 tables, 0 joins).
* join_proofs.md and joins.json have the same joins (none) and the same tables and row counts: pass (checked in code).
* No row-level values from sensitive columns: pass (only counts).
* Every candidate cross-system join has numbers and a query: pass trivially (none exist given the declared systems).

## Assumptions

* Table `system`, `grain`, `primary_key` and `row_count` in joins.json come from session 20's scope and this session's queries; session 04's profiles did not exist yet when written. If session 04 writes a different grain wording, the gate's consistency check should compare keys and counts.

## Requests and notes for other sessions

* Session 04: the claim-to-policy join, the currency check on the `loss_claims_financial_detail` path (requested by session 21) and the Eclipse-to-party `global_party_id` 1001 fan-out are within-system joins and belong in `docs/data_profiles/joins.json`.
* Owner / Gate 1: if Eclipse, PAS and the party master should be treated as separate systems, split `sources.systems` in `project.yaml` and rerun init; session 22 would then prove those joins.

## Files

* `docs/joins/join_proofs.md` (new)
* `docs/joins/joins.json` (new)
