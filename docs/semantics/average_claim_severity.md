---
term: Average Claim Severity
synonyms: [severity, average cost per claim]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Claim Frequency, Incurred Loss]
sources: ['https://www.casact.org/sites/default/files/2021-03/5_complete_textref.pdf#page=546', 'https://www.irmi.com/articles/expert-commentary/measuring-exposure-in-business-insurance']
---
## Definition

Total losses divided by the number of claims (CAS, IRMI).

## Business context

Tracks the size of an average cargo claim by year, client and conveyance.

## Data usage

Source tables: published.loss_claims_financial_detail, published.loss_claims

sum(incurred_total) / count(distinct claim_id), per currency or in USD.
