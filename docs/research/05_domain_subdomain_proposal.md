# 05 Domain / Subdomain Proposal — marine_cargo_loss_ratio

## Proposed domain
* Name: marine_cargo_loss_ratio
* Description: Marine cargo claims, premium and loss ratio by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average as its own population.

Table names below are `<schema>.<table>` relative to the source catalog in `docs/plans/de_sources.json` (the semantic layer will read the published tables designed in session 23; this split carries over to them).

## Subdomains
| subdomain | description | source tables | candidate metric views | glossary terms |
|---|---|---|---|---|
| loss_ratio | Premium, line share and loss ratios at policy / underwriting-year grain | `raw.pas_policy`, `published.claim_policy`, `published.claims_stats_policy_summary`, `raw.fx_rates` (shared), `raw.client_party` (shared) | mv_marine_cargo_loss_ratio_policy, mv_marine_cargo_premium | Loss Ratio, Net Loss Ratio, Paid Loss Ratio, Written Premium, Earned Premium, Deposit Premium, Open Cover, Underwriting Year, Accident Year, Subscription Line, Reporting Currency Conversion |
| claims | Claim movements and balances: paid, outstanding, incurred, recoveries, frequency, severity, general average | `raw.eclipse_loss`, `published.loss_claims`, `published.loss_claims_financial_detail`, `published.claims_stats_claim_lines`, `raw.fx_rates` (shared), `raw.client_party` (shared) | mv_marine_cargo_claims_financials, mv_marine_cargo_claims_activity, mv_marine_cargo_general_average | Incurred Loss, Paid Loss, Outstanding Claim Reserve, Recoveries, Claim Frequency, Average Claim Severity, Paid-to-Incurred Ratio, General Average, Particular Average, Conveyance |
| build_quality | Pipeline contract checks, test assertions and report parsing results (operational, not business KPIs) | `published.contract_check_results`, `published.test_results`, `published.report_parse_results` | none proposed (likely excluded in session 20 scope) | none |

## Shared dimensions
| table | used by subdomains | home subdomain (tie-break) |
|---|---|---|
| `raw.fx_rates` | loss_ratio, claims | loss_ratio (USD needed by the three loss ratio KPIs and premium; claims KPIs also need it, tie broken by listing order) |
| `raw.client_party` | loss_ratio, claims | loss_ratio (client is the request's main loss ratio dimension; tie broken by listing order) |

## Rationale
* The request separates premium-side ratios from claim-side measures; KPIs in [02_kpi_definitions.md](02_kpi_definitions.md) split cleanly: ratios and premium need policy tables, while paid / outstanding / recoveries / frequency / severity / GA need claim tables. Loss ratio metric views will join claims to policy, so the claims tables are also read by `loss_ratio` views; their home stays `claims`.
* General average is tracked as its own population because GA adjustments take years ([Gard Rule 41: General average](https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/)) and follow a separate contribution process ([CMI Guidelines relating to General Average](https://comitemaritime.org/wp-content/uploads/2019/01/CMI-GA-GUIDELINES-finalAssembly.pdf#page=1)); it is a metric view in `claims`, not a separate subdomain.
* Underwriting-year basis follows [NAIC APPTF 2021](https://content.naic.org/sites/default/files/call_materials/APPTF%207.27.2021%20Summer%20National%20Meeting.pdf#page=139).
* About five metric views in total, far below `max_metric_views_per_agent` (30): one agent is expected.

## Alternatives considered
* One subdomain for everything: simplest, but loses the premium vs claims distinction that UC pages and agent instructions use.
* A separate `general_average` subdomain: rejected; GA has one or two views and shares every table with `claims`.

## Owner decisions needed
* [ ] Create the domain and subdomains in UC (opt-in)
* [ ] Confirm `build_quality` tables are out of the semantic layer

## Sources
1. [Gard Rule 41: General average](https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/) — Gard
2. [CMI Guidelines relating to General Average](https://comitemaritime.org/wp-content/uploads/2019/01/CMI-GA-GUIDELINES-finalAssembly.pdf#page=1) — CMI, 2016
3. [NAIC APPTF Summer National Meeting 2021](https://content.naic.org/sites/default/files/call_materials/APPTF%207.27.2021%20Summer%20National%20Meeting.pdf#page=139) — NAIC
4. [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37) — NAIC
