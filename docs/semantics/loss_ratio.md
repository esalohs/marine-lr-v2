---
term: Loss Ratio
synonyms: [incurred loss ratio, gross loss ratio, LR]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Incurred Loss, Earned Premium, Written Premium, Net Loss Ratio, Underwriting Year]
sources: ['https://content.naic.org/glossary-insurance-terms?id=37']
---
## Definition

Incurred losses as a percentage of earned premium (NAIC).

## Business context

The headline marine cargo underwriting KPI, read by underwriting year, client and conveyance. Gross of recoveries unless stated; general average claims are tracked as their own population.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.pas_policy, published.claims_stats_policy_summary

Proxy: premium is written gross premium from raw.pas_policy (gross_premium x hereto_share_pct, to confirm), not earned or final adjusted premium.

sum(incurred_total) / sum(premium) per underwriting year x client x currency; USD variant converts both sides with raw.fx_rates. Name the measure for its basis, e.g. Incurred Loss Ratio (Written Premium). published.claims_stats_policy_summary.loss_ratio is a precomputed USD reference (null when premium is zero).
