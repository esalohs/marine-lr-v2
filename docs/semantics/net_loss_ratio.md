---
term: Net Loss Ratio
synonyms: [loss ratio net of recoveries, net incurred loss ratio]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Loss Ratio, Recoveries, Incurred Loss]
sources: ['https://www.casact.org/sites/default/files/2021-03/5_Friedland.pdf#page=335', 'https://content.naic.org/glossary-insurance-terms?id=37']
---
## Definition

Incurred losses after subtracting salvage and subrogation recoveries, as a percentage of earned premium.

## Business context

One of the two choices that move the marine cargo answer: gross vs net of recoveries. Requested alongside the gross ratio.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.pas_policy

Proxy: premium is written gross premium from raw.pas_policy (gross_premium x hereto_share_pct, to confirm), not earned or final adjusted premium.

(sum(incurred_total) - sum(recovered_total)) / sum(premium); which recovery columns count is an open owner question.
