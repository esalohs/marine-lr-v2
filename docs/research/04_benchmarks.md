# 04 Benchmarks — marine_cargo_loss_ratio

## Summary
IUMI publishes cargo loss ratios by underwriting year and region and the global cargo premium; Lloyd's publishes results for its broad marine class. Recent European cargo underwriting-year loss ratios sit roughly in the high 40s to low 50s percent, and IUMI notes that underwriting-year results develop as claims are reported. No public benchmark was found for claim frequency, severity, paid-to-incurred or the general average share of cargo losses; those are `not found`. The source data is synthetic, so benchmarks are context for plausibility checks, not targets.

## Findings

| kpi | value_or_range | tier | as_of | source |
|---|---|---|---|---|
| Cargo loss ratio, Europe, underwriting year 2024 | about 46%-50% (series dependent; still developing) | market average | IUMI Stats 2025 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=18) |
| Cargo loss ratio, Europe, underwriting year 2023 | about 48%-51% | market average | IUMI Stats 2025 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=18) |
| Cargo loss ratio, Europe, underwriting year 2022 | about 52% | market average | IUMI Stats 2025 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=18) |
| Cargo loss ratio, Europe, underwriting year 2021 | about 56%-60% | market average | IUMI Stats 2025 | [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=18) |
| Cargo loss ratio by region, 2025 | Europe about 40%; Latin America about 45%; Asia just below 70%; United States about 40% (about 75% in 2024; possible under-reporting) | regional average | 2026 release | [Facts & Figures Press Release 2026 - IUMI](https://iumi.com/statistics/facts-figures-press-release-2026/) |
| Global cargo premium | USD 22.1bn (2023); USD 22.64bn (2024); USD 24.2bn (2025, 57% of global marine premium) | market total | 2025-2026 releases | [IUMI Press Release Facts and Figures 2024](https://iumi.com/wp-content/uploads/2025/09/Press-realease-Fact-and-Figures-2024.pdf#page=2); [A stable cargo marine insurance market but uncertainty looms - IUMI](https://iumi.com/news/press-release/a-stable-cargo-marine-insurance-market-but-uncertainty-looms-warns-iumi/); [IUMI Stats Report 2026](https://iumi.com/statistics/iumi-stats-report-2026/); [Facts & Figures Press Release 2026 - IUMI](https://iumi.com/statistics/facts-figures-press-release-2026/) |
| Lloyd's Marine, Aviation and Transport, 2024 | accident year ratio 92.9%; combined ratio 104.3%; GWP GBP 4.507bn | Lloyd's class (not cargo only; combined ratio includes expenses) | 2024 | [V2 - Lloyd's Annual Report 2024](https://assets.lloyds.com/media/530f990a-cdf1-4f3c-b776-4908cba51966/Lloyd%27s-Annual-Report-2024.pdf#page=34) |
| Lloyd's Marine, Aviation and Energy, 2025 | accident year ratio 92.2%; GWP GBP 6.826bn; cargo pricing stronger than hull | Lloyd's class (not cargo only) | 2025 | [Lloyd's Annual Report 2025](https://assets.lloyds.com/media-651c0e64-c1d0-4f97-90f7-883c69fe2ef2/bbcf0d56-4d47-4bbf-b848-176069bc1c64/2025%20Lloyd%27s%20Annual%20Report%20%281%29.pdf#page=35) |
| Net (of recoveries) cargo loss ratio | not found | | | |
| Cargo claim frequency | not found | | | |
| Cargo average claim severity | not found | | | |
| Cargo paid-to-incurred ratio by maturity | not found | | | |
| General average share of cargo incurred | not found | | | |

### Development
* Underwriting-year loss ratios develop over time because of reporting lags ([IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=18)); cargo is analysed as a comparatively stable, faster-moving line ([IUMI Stats Report 2025, p. 34](https://iumi.com/wp-content/uploads/2025/11/IUMI-Stats-Report-2025.pdf#page=36)). General average adjustments can take many years ([Gard Rule 41: General average](https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/)).

## Relevance to the source tables
| Finding | Table / column | How it is used (measure, dimension, filter, page) |
|---|---|---|
| UW-year loss ratio range | `published.claims_stats_policy_summary.loss_ratio`; derived ratio from `published.loss_claims_financial_detail` and `raw.pas_policy` | plausibility check only (synthetic data); UC page context |
| Development of recent years | `raw.eclipse_loss.MovementDate`; `published.loss_claims_financial_detail.valued_as_of` | label immature underwriting years |

## Open questions
* Does the owner want benchmark lines in agent instructions or pages, given the data is synthetic?

## Sources
1. [IUMI Stats 2025](https://iumi.com/wp-content/uploads/2026/02/IUMI-Stats-Report-2025-2.pdf#page=18) — IUMI
2. [IUMI Stats Report 2025, p. 34](https://iumi.com/wp-content/uploads/2025/11/IUMI-Stats-Report-2025.pdf#page=36) — IUMI, 2025
3. [Facts & Figures Press Release 2026 - IUMI](https://iumi.com/statistics/facts-figures-press-release-2026/) — IUMI, 2026
4. [IUMI Press Release Facts and Figures 2024](https://iumi.com/wp-content/uploads/2025/09/Press-realease-Fact-and-Figures-2024.pdf#page=2) — IUMI, 2025
5. [A stable cargo marine insurance market but uncertainty looms - IUMI](https://iumi.com/news/press-release/a-stable-cargo-marine-insurance-market-but-uncertainty-looms-warns-iumi/) — IUMI
6. [IUMI Stats Report 2026](https://iumi.com/statistics/iumi-stats-report-2026/) — IUMI, 2026
7. [V2 - Lloyd's Annual Report 2024](https://assets.lloyds.com/media/530f990a-cdf1-4f3c-b776-4908cba51966/Lloyd%27s-Annual-Report-2024.pdf#page=34) — Lloyd's
8. [Lloyd's Annual Report 2025](https://assets.lloyds.com/media-651c0e64-c1d0-4f97-90f7-883c69fe2ef2/bbcf0d56-4d47-4bbf-b848-176069bc1c64/2025%20Lloyd%27s%20Annual%20Report%20%281%29.pdf#page=35) — Lloyd's
9. [Gard Rule 41: General average](https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/) — Gard
