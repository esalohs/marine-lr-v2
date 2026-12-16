---
term: Outstanding Claim Reserve
synonyms: [outstanding, case reserve, OS]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Incurred Loss, Paid Loss]
sources: ['https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164', 'https://content.naic.org/sites/default/files/publication-app-manual.pdf#page=417']
---
## Definition

The case reserve balance still expected to be paid on reported claims at the valuation date; held gross of anticipated salvage and subrogation (NAIC).

## Business context

Unpaid part of incurred; large for immature years and for general average claims still being adjusted.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss, published.claims_stats_claim_lines

sum(outstanding_total) at the current valuation; raw OutstandingClaim and OutStandingFees are balances as at each movement, take the latest (IsActive), never sum over movements.
