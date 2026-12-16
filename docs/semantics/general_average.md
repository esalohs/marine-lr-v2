---
term: General Average
synonyms: [GA, general average claim]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Particular Average, Incurred Loss, Loss Ratio]
sources: ['https://comitemaritime.org/wp-content/uploads/2019/01/CMI-GA-GUIDELINES-finalAssembly.pdf#page=1', 'https://www.gard.no/rules-statutes-and-guidances/document/risks-covered-rule-41-general-average/', 'https://comitemaritime.org/work/york-antwerp-rules-yar/']
---
## Definition

An extraordinary sacrifice or expenditure made for the common safety of a maritime adventure, shared by all saved interests in proportion to contributory value under the York-Antwerp Rules (2016).

## Business context

GA adjustments can take many years, so GA claims are tracked as their own population and kept out of mature-year loss ratio comparisons.

## Data usage

Source tables: raw.eclipse_loss, published.loss_claims, published.loss_claims_financial_detail, published.claims_stats_claim_lines

Proxy: no explicit GA flag; the GA population will come from a coded column once EDA confirms its values.

sum(incurred_total) where the claim is GA, reported beside the non-GA loss ratio.

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.ClaimType, published.loss_claims.cause_of_loss_code, published.claims_stats_claim_lines.kind
