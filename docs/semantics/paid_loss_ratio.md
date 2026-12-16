---
term: Paid Loss Ratio
synonyms: [paid LR]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Loss Ratio, Paid Loss]
sources: ['https://content.naic.org/industry_private_flood_data_call.htm']
---
## Definition

Paid losses as a percentage of premium; NAIC data calls use written premium as the base.

## Business context

Shows cash development against premium; rises toward the incurred loss ratio as an underwriting year matures.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.pas_policy

Proxy: premium is written gross premium from raw.pas_policy (gross_premium x hereto_share_pct, to confirm), not earned or final adjusted premium.

sum(paid_total) / sum(premium) per underwriting year.
