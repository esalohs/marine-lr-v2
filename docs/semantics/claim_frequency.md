---
term: Claim Frequency
synonyms: [frequency, claims per policy]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Average Claim Severity, Loss Ratio]
sources: ['https://www.casact.org/sites/default/files/2021-03/5_complete_textref.pdf#page=546']
---
## Definition

Number of claims divided by number of exposures (CAS).

## Business context

Separates many-small from few-large loss patterns.

## Data usage

Source tables: published.loss_claims, published.claim_policy

Proxy: claims per policy, not per declared-value exposure (no exposure column).

count(distinct claim_id) / count(distinct claim_policy_id); a split-currency claim counts once.
