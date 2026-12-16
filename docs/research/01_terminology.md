# 01 Terminology — marine_cargo_loss_ratio

## Summary
Marine cargo insurance covers goods in transit (and, under extensions, in storage) and is usually written on open covers, where shipments are declared and premium adjusts against declared values. Risks are commonly placed in a subscription market, with several carriers each taking a share (line) of one limit. Loss ratio work in this domain turns on three choices: the premium basis (deposit, adjusted, written or earned), whether losses are gross or net of recoveries, and the year basis (underwriting year vs accident year). General average is a distinct, slow-adjusting loss mechanism that is tracked as its own population.

## Findings

### Cover and premium
* **Open cover / open policy**: a continuing arrangement under which shipments are covered automatically as declared, instead of one policy per shipment ([Guide to Marine Cargo Insurance, glossary](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66)).
* **Declarations**: the assured's periodic reporting of shipments under an open policy, from which exposure and premium are calculated; annual open policies carry a minimum and deposit premium ([China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/)).
* **Deposit premium / adjustment premium**: the deposit is paid up front and later adjusted against the declared values; IUMI's glossary uses "additional premium" for premium charged during the currency of the policy ([Guide to Marine Cargo Insurance, glossary](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66)).
* **Written vs earned premium**: earned premium is the part of premium allocated to the exposure of the period ([Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37)); written premium is booked when the policy is written and is tracked separately in statutory schedules ([Prod Serv - Schedule P - NAIC](https://content.naic.org/prod_serv_idp_sched_p.htm)).
* **Institute Cargo Clauses (ICC A, B, C)**: the standard market cargo clauses; all three provide for general average and salvage ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=68)).

### Conveyance, voyage and location
* **Conveyance**: the means of carriage of a shipment; cargo underwriting uses a **per conveyance limit** ([Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=19)).
* **Voyage / adventure**: IUMI defines the *adventure* as "the insured voyage" ([Guide to Marine Cargo Insurance, glossary](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66)).
* Lloyd's risk-location guidance treats marine cargo locations by transit and storage ([Marine - Lloyd's](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine)).

### Placement
* **Subscription policy**: insurance placed with several insurers, each subscribing a proportion of the cover ([Claims Q and A - Brokers - Lloyd's](https://www.lloyds.com/about-lloyds/our-market/claims/claims-q-and-a-brokers)). Each subscriber's share is its **line**; the lead underwriter sets terms for followers ([Line slips - Lloyd's](https://www.lloyds.com/market-resources/delegated-authorities/market-knowledge/line-slips)). Market terms are collected in the [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms).

### Losses
* **Incurred loss**: reported (case) incurred = paid + case reserve; ultimate incurred adds IBNR ([Financial Reporting - CAS](https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164)).
* **Recoveries (salvage, subrogation)**: amounts recovered against claims; NAIC statutory guidance keeps case reserves gross of anticipated salvage and subrogation ([2026 Accounting Practices and Procedures Manual - NAIC](https://content.naic.org/sites/default/files/publication-app-manual.pdf#page=417); [How's the Recovery? Salvage and Subrogation - NAIC](https://content.naic.org/research/jir/hows-recovery-salvage-and-subrogation-property-liability-insurance-industry)).
* **Particular average**: a partial loss borne by the owner of the affected interest alone; IUMI defines *average* as partial loss ([Guide to Marine Cargo Insurance, glossary](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66)).
* **General average (GA)**: an extraordinary sacrifice or expenditure made for the common safety of the maritime adventure, apportioned among the saved interests by contributory value; adjusted by an independent average adjuster, usually under the York-Antwerp Rules ([CMI Guidelines relating to General Average, 2016](https://comitemaritime.org/wp-content/uploads/2019/01/CMI-GA-GUIDELINES-finalAssembly.pdf#page=1)). The current York-Antwerp Rules are the **2016** version, with a technical alteration to Rule XXI made in 2022 ([York-Antwerp Rules (YAR) - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/); [CMI GA Guidelines, Oct 2022](https://comitemaritime.org/wp-content/uploads/2023/01/CMI-GA-Guidelines.pdf#page=2)).
* **GA security**: average bond, cash deposit or average guarantee from an insurer, before cargo is released ([CMI GA Guidelines and Security Forms - CMI](https://comitemaritime.org/work/cmi-general-average-guidelines-and-security-forms/)).

### Year basis
* **Accident year**: losses occurring in the year over premium earned in the year ([Lloyd's CMR Guidebook, glossary](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf#page=43)).
* **Underwriting year** (policy year): premium and losses assigned to the year the policy was written ([NAIC APPTF Summer National Meeting 2021](https://content.naic.org/sites/default/files/call_materials/APPTF%207.27.2021%20Summer%20National%20Meeting.pdf#page=139)).

### Currency
* **Original (native) currency vs reporting currency**: IAS 21 records foreign-currency transactions at the spot rate on the transaction date and retranslates monetary items (such as outstanding claims) at the closing rate ([IAS 21 - IFRS Foundation](https://www.ifrs.org/content/dam/ifrs/publications/pdf-standards/english/2024/issued/part-a/ias-21-the-effects-of-changes-in-foreign-exchange-rates.pdf#page=9)).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Underwriting year | `raw.pas_policy.inception`, `raw.eclipse_loss.PolicyInception`, `published.claim_policy.policy_effective_date` | dimension: year of policy inception |
| Client / insured | `raw.pas_policy.client_name`, `insured_name`; `raw.client_party` (`is_broker_office`); `published.loss_claims.client_party_id` | dimension; broker office must not be used as the insured |
| Conveyance / voyage / location | `raw.eclipse_loss.LocationName`, `DetailedLossLocation`; `published.loss_claims.risk_location_id`; `published.claims_stats_claim_lines.location` | dimension (no vessel or voyage id column in the metadata) |
| Subscription line | `raw.pas_policy.hereto_share_pct`; `raw.eclipse_loss.ParticipationName`, `ParticipationType` | share applied to premium; participation grain of claims |
| Paid / outstanding / incurred | `published.loss_claims_financial_detail.paid_*`, `outstanding_*`, `incurred_*`; `raw.eclipse_loss.PaidIndemnity`, `OutstandingClaim`, `TotalIncurred`, `PaidFees`, `OutStandingFees` | measures |
| Recoveries | `published.loss_claims_financial_detail.recovered_*`; `raw.eclipse_loss.RecoverySalvage`, `RecoverySubrogation`, `RecoveryIndemnity`, `RecoveryEstimated` | measure for net of recoveries |
| Premium | `raw.pas_policy.gross_premium` (written, native currency); `published.claims_stats_policy_summary.gross_premium_usd` | loss ratio denominator (no earned, deposit or adjusted premium column) |
| General average | no explicit GA column; candidates `raw.eclipse_loss.ClaimType`, `published.loss_claims.cause_of_loss_code`, `published.claims_stats_claim_lines.kind` | filter, to confirm in EDA |
| Currency | `currency_code` columns; `raw.fx_rates` (`rate_type`, `effective_date`, `rate_to_usd`) | USD conversion |

## Open questions
* Which column identifies general average claims (no explicit flag in the metadata)? Deep EDA must report coded values of `ClaimType`, `cause_of_loss_code` and `kind`.
* Is a vessel / voyage identifier available anywhere, or is conveyance represented only by location text?
* Premium basis: the sources carry written gross premium only; there is no deposit vs adjusted or earned premium.

## Sources
1. [Guide to Marine Cargo Insurance](https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66) — IUMI, 2025
2. [China's revised maritime law: Impact on marine insurance | IUMI](https://iumi.com/newsletter-march-2026/chinas-revised-maritime-law-impact-on-marine-insurance/) — IUMI, March 2026
3. [Claims Q and A - Brokers - Lloyd's](https://www.lloyds.com/about-lloyds/our-market/claims/claims-q-and-a-brokers) — Lloyd's
4. [Line slips - Lloyd's](https://www.lloyds.com/market-resources/delegated-authorities/market-knowledge/line-slips) — Lloyd's
5. [Glossary and Acronyms - Lloyd's](https://www.lloyds.com/help/glossary-and-acronyms) — Lloyd's
6. [Marine - Lloyd's](https://www.lloyds.com/market-resources/tools/crystal-plus/risk-location-guidance/class-of-business/marine) — Lloyd's
7. [CMI Guidelines relating to General Average](https://comitemaritime.org/wp-content/uploads/2019/01/CMI-GA-GUIDELINES-finalAssembly.pdf#page=1) — CMI, 2016
8. [York-Antwerp Rules (YAR) - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/) — CMI (YAR 2016, Rule XXI amended 2022)
9. [CMI GA Guidelines and Security Forms - CMI](https://comitemaritime.org/work/cmi-general-average-guidelines-and-security-forms/) — CMI
10. [Glossary of Insurance Terms - NAIC](https://content.naic.org/glossary-insurance-terms?id=37) — NAIC
11. [Financial Reporting - CAS](https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164) — Casualty Actuarial Society
12. [Lloyd's CMR Guidebook](https://assets.lloyds.com/assets/pdf-core-market-returns-cmr-cmr-guidebook/1/CMR-Guidebook.pdf#page=43) — Lloyd's
13. [IAS 21 The Effects of Changes in Foreign Exchange Rates](https://www.ifrs.org/content/dam/ifrs/publications/pdf-standards/english/2024/issued/part-a/ias-21-the-effects-of-changes-in-foreign-exchange-rates.pdf#page=9) — IFRS Foundation, 2024 issued standards
