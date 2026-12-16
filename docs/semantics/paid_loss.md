---
term: Paid Loss
synonyms: [paid indemnity, paid claims]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Incurred Loss, Paid-to-Incurred Ratio]
sources: ['https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164']
---
## Definition

Losses actually paid to date, including paid fees where the basis says so.

## Business context

Cash measure of claims; with outstanding it makes incurred.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss

sum(paid_total); raw PaidIndemnity and PaidFees are incremental signed movements, summed over movements.
