# 02 KPI Definitions — marine_cargo_loss_ratio

## Summary
The headline KPI is the incurred loss ratio: incurred losses over earned premium ([Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37)). The request asks for it by underwriting year, client and conveyance, gross and net of recoveries, in original currency and USD, with general average tracked separately. The source tables carry written gross premium only, so every premium-based ratio here is a proxy on written premium. Supporting KPIs (paid, outstanding, recoveries, frequency, severity, paid-to-incurred) follow CAS / IRMI definitions.

## Findings

### KPI table
| kpi | formula | numerator | denominator | grain | time_period | source | candidate_tables | proxy |
|---|---|---|---|---|---|---|---|---|
| Gross Incurred Loss Ratio | incurred losses / earned premium | paid + outstanding, gross of recoveries | earned premium | underwriting year x client x conveyance x currency | underwriting year, at valuation date | [NAIC glossary](https://content.naic.org/glossary-insurance-terms?id=37) | `published.loss_claims_financial_detail`, `raw.pas_policy`, `published.claims_stats_policy_summary` | yes: written gross premium (share-adjusted), not earned or adjusted premium |
| Net Incurred Loss Ratio | (incurred losses - salvage and subrogation recoveries) / earned premium | incurred - recoveries | earned premium | as above | as above | [Estimating Unpaid Claims Using Basic Techniques - CAS](https://www.casact.org/sites/default/files/2021-03/5_Friedland.pdf#page=335) | `published.loss_claims_financial_detail` (`recovered_*`), `raw.pas_policy` | yes: written gross premium, not earned |
| Paid Loss Ratio | paid losses / premium | paid losses | premium (written in the NAIC data call) | as above | as above | [Industry Private Flood Data Call - NAIC](https://content.naic.org/industry_private_flood_data_call.htm) | `published.loss_claims_financial_detail`, `raw.pas_policy` | yes: written gross premium |
| Incurred Loss | paid + case outstanding (reported incurred) | paid + outstanding | n/a | claim x participation x currency | valuation date | [Financial Reporting - CAS](https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164) | `published.loss_claims_financial_detail` (`incurred_total`), `raw.eclipse_loss` (`TotalIncurred`) | no (case incurred; no IBNR in sources) |
| Paid Loss | sum of paid movements | paid indemnity + paid fees | n/a | claim x participation x currency | cumulative to valuation | [Financial Reporting - CAS](https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164) | `published.loss_claims_financial_detail` (`paid_total`), `raw.eclipse_loss` (`PaidIndemnity`, `PaidFees`) | no |
| Outstanding Claim Reserve | case reserve balance at valuation | outstanding claim + outstanding fees | n/a | claim x participation x currency | valuation date | [Financial Reporting - CAS](https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164) | `published.loss_claims_financial_detail` (`outstanding_total`), `raw.eclipse_loss` (`OutstandingClaim`, `OutStandingFees`) | no |
| Recoveries | salvage + subrogation (+ other recoveries) | recovered amounts | n/a | claim x participation x currency | cumulative to valuation | [How's the Recovery? - NAIC](https://content.naic.org/research/jir/hows-recovery-salvage-and-subrogation-property-liability-insurance-industry) | `published.loss_claims_financial_detail` (`recovered_total`), `raw.eclipse_loss` (`RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated`) | no |
| Gross Written Premium | sum of written premium x line share | written premium | n/a | policy x currency | underwriting year | [Prod Serv - Schedule P - NAIC](https://content.naic.org/prod_serv_idp_sched_p.htm) | `raw.pas_policy` (`gross_premium`, `hereto_share_pct`), `published.claims_stats_policy_summary` (`gross_premium_usd`) | no |
| Earned Premium | premium allocated to the exposure of the period | earned premium | n/a | policy | period | [NAIC glossary](https://content.naic.org/glossary-insurance-terms?id=37) | none | not computable |
| Claim Frequency | number of claims / number of exposures | claim count | earned exposures | underwriting year x client | underwriting year | [Basic Ratemaking - CAS](https://www.casact.org/sites/default/files/2021-03/5_complete_textref.pdf#page=546) | `published.loss_claims`, `published.claim_policy` | yes: claims per policy, no declared-value exposure |
| Average Claim Severity | losses / number of claims | incurred losses | claim count | underwriting year x client x currency | underwriting year | [Basic Ratemaking - CAS](https://www.casact.org/sites/default/files/2021-03/5_complete_textref.pdf#page=546); [Measuring Exposure in Business Insurance - IRMI](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) | `published.loss_claims_financial_detail`, `published.loss_claims` | no |
| Paid-to-Incurred Ratio | paid losses / incurred losses | paid | incurred | underwriting year | valuation date | [CAS syllabus ch. 3](https://www.casact.org/sites/default/files/2021-10/syllabus_ch3.pdf#page=7) | `published.loss_claims_financial_detail` | no |
| General Average Incurred | incurred losses of the GA population, tracked separately | GA incurred | n/a | underwriting year x client x currency | valuation date | [CMI Guidelines relating to General Average](https://comitemaritime.org/wp-content/uploads/2019/01/CMI-GA-GUIDELINES-finalAssembly.pdf#page=1); [Gard Rule 41: General average](https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/) | `raw.eclipse_loss`, `published.loss_claims`, `published.loss_claims_financial_detail` | yes: GA population taken from a coded claim type / cause column still to be confirmed in EDA |
| Combined Ratio | loss ratio + expense ratio | losses + expenses | earned premium | year | year | [V2 - Lloyd's Annual Report 2024](https://assets.lloyds.com/media/530f990a-cdf1-4f3c-b776-4908cba51966/Lloyd%27s-Annual-Report-2024.pdf#page=34) | none | not computable |

### Notes on the formulas
* **Premium basis.** The standard denominator is earned premium ([NAIC glossary](https://content.naic.org/glossary-insurance-terms?id=37)); some data calls use written premium ([Industry Private Flood Data Call - NAIC](https://content.naic.org/industry_private_flood_data_call.htm)). For open covers the deposit premium is adjusted against declared values ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66)); the sources hold neither the deposit nor the adjusted premium, so the proxy ratios name the basis: written gross premium.
* **Gross vs net.** Case reserves are held gross of anticipated salvage and subrogation ([NAIC Accounting Practices and Procedures Manual](https://content.naic.org/sites/default/files/publication-app-manual.pdf#page=417)); net loss subtracts recoveries ([Estimating Unpaid Claims Using Basic Techniques - CAS](https://www.casact.org/sites/default/files/2021-03/5_Friedland.pdf#page=335)).
* **Year basis.** Underwriting year assigns losses and premium to the year the policy was written ([NAIC APPTF 2021](https://content.naic.org/sites/default/files/call_materials/APPTF%207.27.2021%20Summer%20National%20Meeting.pdf#page=139)); accident year uses the year of occurrence over premium earned in the year ([Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf#page=43)). The request asks for underwriting year.
* **Currency.** Do not sum across currencies. USD amounts use a rate on or before the valuation date; IAS 21 retranslates monetary items such as outstanding balances at the closing rate ([IAS 21 - IFRS Foundation](https://www.ifrs.org/content/dam/ifrs/publications/pdf-standards/english/2024/issued/part-a/ias-21-the-effects-of-changes-in-foreign-exchange-rates.pdf#page=11)). The source FX table offers several rate types; the column comments name one as the report default.
* **General average** takes years to adjust ([Gard Rule 41: General average](https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/)), so it is reported as its own population and excluded from (or shown beside) the mature-year loss ratio.
* **Proxy naming.** Measures on written premium should be named for their basis, e.g. `Incurred Loss Ratio (Written Premium)`, not `Loss Ratio`.

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Precomputed loss ratio | `published.claims_stats_policy_summary.loss_ratio`, `incurred_usd`, `gross_premium_usd` | reconciliation reference for the USD ratio at policy grain |
| Participation x currency grain | `published.loss_claims_financial_detail` (`is_current`, `valued_as_of`) | measure source; filter to the current valuation |
| Movement grain | `raw.eclipse_loss` (`MovementDate`, `IsActive`) | balances are as at a movement; paid amounts are incremental |
| Line share | `raw.pas_policy.hereto_share_pct` | premium share |
| FX | `raw.fx_rates` | USD conversion |

## Open questions
* Confirm the premium basis for the ratio (written gross premium is the only one available) and whether the line share is already applied to `gross_premium`.
* Confirm which recoveries count for "net": salvage and subrogation only, or also `RecoveryIndemnity` / `RecoveryEstimated`.
* Confirm the general average identifier (EDA).
* Confirm the FX rate type and date rule for USD (valuation date vs transaction date).

## Sources
1. [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37) — NAIC
2. [Industry Private Flood Data Call - NAIC](https://content.naic.org/industry_private_flood_data_call.htm) — NAIC
3. [2026 Accounting Practices and Procedures Manual - NAIC](https://content.naic.org/sites/default/files/publication-app-manual.pdf#page=417) — NAIC, 2026
4. [Financial Reporting - CAS](https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164) — Casualty Actuarial Society
5. [Estimating Unpaid Claims Using Basic Techniques - CAS](https://www.casact.org/sites/default/files/2021-03/5_Friedland.pdf#page=335) — CAS (Friedland)
6. [Basic Ratemaking - CAS](https://www.casact.org/sites/default/files/2021-03/5_complete_textref.pdf#page=546) — CAS
7. [Measuring Exposure in Business Insurance - IRMI](https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance) — IRMI
8. [CAS syllabus ch. 3](https://www.casact.org/sites/default/files/2021-10/syllabus_ch3.pdf#page=7) — CAS
9. [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf#page=43) — Lloyd's
10. [Gard Rule 41: General average](https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/) — Gard
11. [IAS 21 The Effects of Changes in Foreign Exchange Rates](https://www.ifrs.org/content/dam/ifrs/publications/pdf-standards/english/2024/issued/part-a/ias-21-the-effects-of-changes-in-foreign-exchange-rates.pdf#page=11) — IFRS Foundation
