# Cross-System Join Proofs — marine_lr_v2

Written by session 22 (wave d2, job run 722153674521064). Read-only SQL on serverless. Data: `docs/joins/joins.json`.

## Result: no cross-system joins

`project.yaml` `sources.systems` (and the generated `docs/plans/de_sources.json`) declares **one** source system, `Claims and policy sources`, covering `crb_we_di_uat.raw` and `crb_we_di_uat.published`. All 7 tables marked include in `docs/scope/proposed_scope.md` belong to it, so there is no pair of included tables from different source systems. Every join between them (claim to policy, claim to client, financial detail to claim, Eclipse to party via `global_party_id`, FX lookup) is `within_system` and is profiled by session 04 in `docs/data_profiles/joins.json` / `data_model_summary.md`.

The SDK rule check (`joins.rule_problems`) rejects a `cross_system` join whose tables share a system, so writing these joins here would fail the gate and duplicate session 04.

| left | right | keys | normalisation | match_rate | left_orphans | right_orphans | cardinality | query_used |
|---|---|---|---|---|---|---|---|---|
| (none: one declared source system) | | | | | | | | |

## Tables in scope (checked this session)

Exact `COUNT(*)`, `COUNT(DISTINCT key)` and null count of the key on the full table; key unique and non-null in all 7.

| table | system | primary key | rows |
|---|---|---|---|
| `crb_we_di_uat.published.claim_policy` | Claims and policy sources | `claim_policy_id` | 219 |
| `crb_we_di_uat.published.loss_claims` | Claims and policy sources | `claim_id` | 223 |
| `crb_we_di_uat.published.loss_claims_financial_detail` | Claims and policy sources | `loss_claims_financial_detail_id` | 447 |
| `crb_we_di_uat.raw.pas_policy` | Claims and policy sources | `policy_id` | 219 |
| `crb_we_di_uat.raw.client_party` | Claims and policy sources | `party_id` | 48 |
| `crb_we_di_uat.raw.fx_rates` | Claims and policy sources | (`currency_code`, `rate_type`, `effective_date`) | 30,312 |
| `crb_we_di_uat.raw.eclipse_loss` | Claims and policy sources | `LossId` | 4,553 |

Query used (per table):

```sql
SELECT count(*) n, count(DISTINCT <key cols>) d, count_if(NOT (<key cols> IS NOT NULL)) nulls
FROM <table>;
```

## Notes for Gate 1 (candidate decision, not a data gap)

* The tables come from different upstream applications by name (Eclipse claims `raw.eclipse_loss`, policy admin `raw.pas_policy`, party master `raw.client_party`, FX `raw.fx_rates`, and the curated `published` model), but the project groups them as one system. If the data owner wants Eclipse vs PAS vs party matching proven as cross-system joins, split `sources.systems` in `project.yaml` and rerun `wtw-agentic-de init`; this session would then own those joins.
* Known join risks already measured elsewhere, for session 23: `client_party.global_party_id` 1001 maps to 2 party ids and doubles 342 Eclipse rows (session 21, `docs/reconciliation/controls/client_incurred_claims.md`); `eclipse_loss` covers 209 policies vs 219 in `pas_policy` / `claim_policy` (session 20). Session 04 owns proving these.
