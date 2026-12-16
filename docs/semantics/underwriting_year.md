---
term: Underwriting Year
synonyms: [policy year, year of account, UW year]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Accident Year, Loss Ratio]
sources: ['https://content.naic.org/sites/default/files/call_materials/APPTF%207.27.2021%20Summer%20National%20Meeting.pdf#page=139']
---
## Definition

The year a policy was written; premium and all its losses are assigned to that year regardless of when losses occur.

## Business context

The requested time basis for marine cargo loss ratio; recent years are immature and develop.

## Data usage

Source tables: raw.pas_policy, published.claim_policy, raw.eclipse_loss

year(inception) / year(policy_effective_date) / year(PolicyInception); PolicyNumber also encodes a 2-digit year per column comments.
