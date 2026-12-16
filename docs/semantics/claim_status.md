---
term: Claim Status
synonyms: [open/closed, claim state]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Outstanding Claim Reserve]
sources: ['https://www.casact.org/sites/default/files/2021-03/6U_CAS_Financial_Reporting.pdf#page=164']
---
## Definition

Whether a reported claim is still open (reserve held) or closed at the valuation date.

## Business context

Open claims carry outstanding reserves; closure drives maturity.

## Data usage

Source tables: raw.eclipse_loss, published.loss_claims, published.claims_stats_claim_lines

count by status at the latest movement / current valuation.

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.ClaimStatus, published.loss_claims.claim_status_code, published.claims_stats_claim_lines.claim_status
