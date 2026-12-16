# 03 Regulatory Context — marine_cargo_loss_ratio

## Summary
Marine cargo loss data feeds market reporting (Lloyd's), solvency reporting (Solvency II, where cargo sits in the marine, aviation and transport line), and accounting (IFRS 17 for insurance contracts, IAS 21 for currency translation). Claims files can hold personal data, so UK GDPR applies. The source tables describe themselves (column comments) as synthetic, fictional test fixtures with no real person data, so these rules shape the model's conventions but impose no live reporting obligation on this build.

## Findings

### Lloyd's market reporting
* Lloyd's **Market Data Collections** gather syndicate premium, claims, expenses, exposure and reinsurance data, among other things to meet PRA Solvency II pillar 3 obligations ([Market Data Collections - Lloyd's](https://www.lloyds.com/mdc)).
* Lloyd's **Reporting Standards** require a standard core data set for risk, premium and claims reporting by delegated authorities ([Reporting standards - Lloyd's](https://www.lloyds.com/market-resources/delegated-authorities/market-knowledge/reporting-standards)).
* Lloyd's runs central claims processes including major-loss reporting and claims performance oversight ([Claims for market participants - Lloyd's](https://www.lloyds.com/market-resources/claims-for-market-participants)).

### Solvency II
* The EIOPA reporting package uses a closed list of lines of business that includes **Marine, aviation and transport insurance**; cargo is reported inside it, not as its own line ([Navigating the Solvency II reporting and disclosure package - EIOPA](https://www.eiopa.europa.eu/system/files/2019-03/navigating_through_the_solvency_ii_reporting_and_disclosure_package_0.pdf#page=98)).

### Accounting
* **IFRS 17 Insurance Contracts** sets the principles for recognition, measurement, presentation and disclosure of insurance contracts ([IFRS 17 Insurance Contracts - IFRS Foundation](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-17-insurance-contracts/)).
* **IAS 21**: foreign-currency transactions are recorded at the spot rate at the transaction date; monetary items are retranslated at the closing rate ([IAS 21 - IFRS Foundation](https://www.ifrs.org/content/dam/ifrs/publications/pdf-standards/english/2024/issued/part-a/ias-21-the-effects-of-changes-in-foreign-exchange-rates.pdf#page=9); [IAS 21 - IAS Plus](https://www.iasplus.com/en/standards/ias/ias21)). Lloyd's syndicate accounts show claims reserves held in GBP, USD and CAD with USD as a functional currency ([Syndicate Accounts - Lloyd's](https://assets.lloyds.com/media-651c0e64-c1d0-4f97-90f7-883c69fe2ef2/e2589d8b-a282-405c-b20a-e47fcd979a37/0510_Accounts_2025Q4_20260220_093951.html)).

### General average rules
* GA adjustments follow the **York-Antwerp Rules 2016** (CMI's recommended version; Rule XXI technically altered in 2022) ([York-Antwerp Rules (YAR) - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/)). YAR 2016 changes included salvage in GA in some cases and an interest-based method under Rules XX and XXI ([Circular 14/16 General Average YAR 2016 - UK P&I](https://www.ukpandi.com/news-and-resources/circulars/article/rulebook-folder/circular-1416-general-average-york-antwerp-rules-yar-2016/)).

### Privacy
* Under UK GDPR, organisations must assess security incidents for personal data breaches and report qualifying breaches to the ICO ([Personal data breaches: a guide - ICO](https://ico.org.uk/for-organisations/report-a-breach/personal-data-breach/personal-data-breaches-a-guide/)). Claimant names are the main personal field in claims data; in the sources `claimant_name` is null and described as "no real person data".

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| Cargo inside MAT line | `published.loss_claims.coverage_type`, `lob_id`; `raw.eclipse_loss.ClassOfBusiness` | dimension; filter to marine cargo |
| IAS 21 rates | `raw.fx_rates` (`rate_type`, `effective_date`) | USD conversion rule (closing rate at valuation for balances) |
| Personal data | `published.loss_claims.claimant_name` (null) | exclude from metric views and agents |
| Fixture / quality flags | `is_inconsistent`, `consistency_grade`, `error_details` columns | filter to consistent rows |

## Open questions
* Is any regulatory view (Solvency II MAT, IFRS 17 cohorts) in scope, or only the management loss ratio requested?
* Owner to confirm the source data stays synthetic in every environment (no personal data handling needed).

## Sources
1. [Market Data Collections - Lloyd's](https://www.lloyds.com/mdc) — Lloyd's
2. [Reporting standards - Lloyd's](https://www.lloyds.com/market-resources/delegated-authorities/market-knowledge/reporting-standards) — Lloyd's
3. [Claims for market participants - Lloyd's](https://www.lloyds.com/market-resources/claims-for-market-participants) — Lloyd's
4. [Navigating the Solvency II reporting and disclosure package - EIOPA](https://www.eiopa.europa.eu/system/files/2019-03/navigating_through_the_solvency_ii_reporting_and_disclosure_package_0.pdf#page=98) — EIOPA, 2019
5. [IFRS 17 Insurance Contracts - IFRS Foundation](https://www.ifrs.org/issued-standards/list-of-standards/ifrs-17-insurance-contracts/) — IFRS Foundation
6. [IAS 21 The Effects of Changes in Foreign Exchange Rates](https://www.ifrs.org/content/dam/ifrs/publications/pdf-standards/english/2024/issued/part-a/ias-21-the-effects-of-changes-in-foreign-exchange-rates.pdf#page=9) — IFRS Foundation, 2024 issued standards
7. [IAS 21 - IAS Plus](https://www.iasplus.com/en/standards/ias/ias21) — Deloitte IAS Plus
8. [Syndicate Accounts - Lloyd's](https://assets.lloyds.com/media-651c0e64-c1d0-4f97-90f7-883c69fe2ef2/e2589d8b-a282-405c-b20a-e47fcd979a37/0510_Accounts_2025Q4_20260220_093951.html) — Lloyd's, 2025 Q4
9. [York-Antwerp Rules (YAR) - CMI](https://comitemaritime.org/work/york-antwerp-rules-yar/) — CMI
10. [Circular 14/16 General Average YAR 2016 - UK P&I](https://www.ukpandi.com/news-and-resources/circulars/article/rulebook-folder/circular-1416-general-average-york-antwerp-rules-yar-2016/) — UK P&I, 2016
11. [Personal data breaches: a guide - ICO](https://ico.org.uk/for-organisations/report-a-breach/personal-data-breach/personal-data-breaches-a-guide/) — ICO
