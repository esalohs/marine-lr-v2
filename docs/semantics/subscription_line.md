---
term: Subscription Line
synonyms: [line, share, hereto share, participation]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Written Premium, Loss Ratio]
sources: ['https://www.lloyds.com/about-lloyds/our-market/claims/claims-q-and-a-brokers', 'https://www.lloyds.com/market-resources/delegated-authorities/market-knowledge/line-slips']
---
## Definition

The proportion of a subscription placement taken by one insurer; several insurers subscribe shares of one limit.

## Business context

Cargo limits are usually subscribed horizontally, so no layer allocation is needed; the line share scales premium and losses.

## Data usage

Source tables: raw.pas_policy, raw.eclipse_loss

hereto_share_pct on the policy; claims at participation grain (ParticipationName, ParticipationType).

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.ParticipationType
