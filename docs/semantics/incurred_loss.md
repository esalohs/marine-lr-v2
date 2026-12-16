---
term: Incurred Loss
synonyms: [total incurred, case incurred, reported loss]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Paid Loss, Outstanding Claim Reserve, Loss Ratio]
sources: ['https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164']
---
## Definition

Paid loss plus case outstanding reserve (reported incurred); ultimate incurred adds IBNR (CAS).

## Business context

Numerator of the loss ratio. Sources hold case incurred only, no IBNR.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss

sum(incurred_total) at claim x participation x currency grain, current valuation (is_current); raw equivalent TotalIncurred on the latest movement (IsActive). Native currency: never sum across currency_code without FX.
