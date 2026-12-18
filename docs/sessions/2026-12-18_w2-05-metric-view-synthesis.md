# Session 05 (wave 2): Metric View YAML Synthesis

Job run 594171174737290, mode edit (allow_execute), continuation 0. Branch `genie-build-marine_lr_v2` confirmed read-only (`.git/HEAD`). No Git commands. Skill `ontology-mv-synthesis` loaded by name (plus platform `metric-views`). SDK wheel 0.1.4 installed in the scratch session from the `sdk_wheels` volume (`__version__` 0.1.4). Read-only SQL only; no registration, no DDL.

## Inputs used

* Data engineering is on: designed on the published tables (`sdk_config.json` `source_schemas`) using `docs/data_profiles/published/` and `reviews/decisions.yaml` (14 Gate 1 decisions; Gate 2 round 1 approved with no questions).
* `docs/research/02_kpi_definitions.md`, `05_domain_subdomain_proposal.md`; glossary `docs/semantics/*.md` (synonyms, subdomains).
* `docs/context/`: no supplemental inputs (00_source_inventory.md), so no extra business-rule filters.

## Metric views

| view | subdomain | source (grain) | joins (verified in published data_model_summary.md) |
|---|---|---|---|
| `mv_marine_cargo_loss_ratio_policy` | loss_ratio | `fact_policy_loss_ratio` (one row per policy, 219, incl. 10 nil-claim) | dim_policy (one_to_one -> many_to_one + rely), dim_client (many_to_one + rely; null key for nil-claim, label Unassigned) |
| `mv_marine_cargo_loss_ratio_claim_financials` | claims | `fact_claim_financial` (one row per claim x currency, 224 rows / 223 claims) | dim_policy (many_to_one + rely), dim_client (many_to_one + rely) |

The fact-to-fact join `fact_claim_financial -> fact_policy_loss_ratio` is not used (fan-out of premium). Research proposed five views (premium, claims activity and general average as separate views); they are the same grain as the two above, so premium is in the policy view and general average is a dimension (`Claim Population`) plus filtered measures, per the one-view-per-process-and-grain rule.

## KPI -> metric view mapping

| KPI (research 02) | metric view | measure |
|---|---|---|
| Gross Incurred Loss Ratio | policy | Gross Incurred Loss Ratio (Written Premium) |
| Net Incurred Loss Ratio | policy | Net Incurred Loss Ratio (Written Premium) |
| Paid Loss Ratio | policy | Paid Loss Ratio (Written Premium) |
| Gross Written Premium | policy | Written Premium (USD) |
| Claim Frequency | policy | Claim Frequency (per Policy) (proxy: claims per policy) |
| Incurred Loss | claim_financials | Gross Incurred Loss (USD), Gross Incurred Loss (Original Currency) |
| Paid Loss | claim_financials | Paid Loss (USD), Paid Loss (Original Currency) |
| Outstanding Claim Reserve | claim_financials | Outstanding Claim Reserve (USD / Original Currency) |
| Recoveries | claim_financials | Recoveries (USD / Original Currency) |
| Average Claim Severity | claim_financials | Average Claim Severity (USD) |
| Paid-to-Incurred Ratio | claim_financials | Paid-to-Incurred Ratio |
| General Average Incurred | claim_financials | General Average Incurred (USD) (and Loss Ratio excl General Average in policy) |
| Earned Premium, Combined Ratio | none | not computable (no earned premium / expense data; Gate 1 earned_premium_data = proceed_without) |

The policy view also carries incurred, paid, outstanding, GA and severity at policy grain so loss ratio questions do not need a second view; the claim view is the home for conveyance, currency, status and GA population cuts.

## Design decisions

* Ratios are sum / sum with `NULLIF(denominator, 0)`; every ratio comment says fraction 0-1. Names carry the basis `(Written Premium)` (Gate 1 premium_basis).
* Client: `COALESCE(party_name, 'Unassigned')` in the policy view so nil-claim policy premium stays in client totals (Gate 1 nil_claim_policy_client).
* Original currency (Gate 1 original_currency_loss_ratio = amounts in original currency, ratio in USD only): native-currency measures return NULL unless the query group has exactly one currency (`CASE WHEN COUNT(DISTINCT currency_code) = 1`), so mixed currencies are never added.
* Loss ratio by conveyance: no premium at conveyance grain (open design point in the published profile). Not modelled as a ratio; instead `Conveyance Share of Incurred Loss` (window measure `range: all` over Conveyance, the verified share pattern). Owner decision note: a loss ratio by conveyance needs an agreed premium allocation rule.
* Claim count in the claim view is `COUNT(DISTINCT claim_id)` (one claim has two currency rows).
* Data caveats are in comments: recoveries 0 (net = gross), accident year = underwriting year, latest underwriting year immature.
* No two-formula KPI needed an owner choice beyond the conveyance note above.

## Materialization ranking

Thresholds from the skill (no different thresholds in the profiles): no table >= 10M rows; neither view has >= 3 joins; the loss ratio is the headline KPI (research 02).

| view | joins | source rows | score | headline KPI | materialized |
|---|---|---|---|---|---|
| mv_marine_cargo_loss_ratio_claim_financials | 2 | 224 | 448 | no | no (no threshold met) |
| mv_marine_cargo_loss_ratio_policy | 2 | 219 | 438 | yes | yes: `loss_ratio_by_year_client` (Underwriting Year, Client Name), relaxed, every 6 hours, refresh_policy auto, cluster_by auto |

1 block in the domain (cap 3).

## Checks

* `python -m genie_ontology_modeled_knowledge_sdk.mv_yaml validate ontology-metric-views/metric_views`: exit 0, "2 file(s) checked: 0 error(s), 0 warning(s)".
* `mv_yaml.render_ddl` with dev parameters: no unresolved `${` in either DDL. No literal catalog/schema/workspace values and no `$$` in either YAML (regex check).
* Read-only SQL equivalents of every dimension and measure expression (same joins) on the published tables: run without error; totals tie to the profiles: 219 policies, premium 136,000,000, gross/net incurred 25,233,969.99, paid 25,158,569.99, outstanding 75,400, GA 92,000, ex-GA 25,141,969.99, 223 claims, overall gross loss ratio 0.1855, 44 client labels incl. Unassigned; claim view 224 rows / 223 claims / 2 open; native incurred NULL across currencies and per currency EUR 1,225,526 / GBP 1,683,995 / USD 21,759,473.
* `manifest.json` written by `manifest.write_manifest` (2 entries, sorted by name, subdomains claims / loss_ratio); `manifest.validate_manifest_json` returns [] from the bundle root.
* `bundle validate --strict --target dev` in `ontology-metric-views`: Validation OK.
* Platform dry run (scratch registration): skipped, no `sql.ddl` authorization in this session; registration (session 06 forEach job) is the first platform check, including the window measure, FILTER measures and materialization block.

## Files

* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_policy.yml` (new)
* `ontology-metric-views/metric_views/marine_cargo_loss_ratio/mv_marine_cargo_loss_ratio_claim_financials.yml` (new)
* `ontology-metric-views/metric_views/manifest.json` (new)

## Requests

None. Owner decision note: loss ratio by conveyance needs a premium allocation rule before it can be added.
