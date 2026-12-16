---
term: Written Premium
synonyms: [gross written premium, GWP]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Earned Premium, Deposit Premium, Loss Ratio, Subscription Line]
sources: ['https://content.naic.org/prod_serv_idp_sched_p.htm']
---
## Definition

Premium booked when a policy is written, before earning.

## Business context

The only premium basis in the sources; used as the loss ratio denominator proxy.

## Data usage

Source tables: raw.pas_policy, published.claims_stats_policy_summary

sum(gross_premium) in currency_code per policy; gross_premium_usd for USD. Whether hereto_share_pct must be applied is to confirm.
