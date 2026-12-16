---
term: Particular Average
synonyms: [partial loss, PA]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [General Average]
sources: ['https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66']
---
## Definition

A partial loss borne by the owner of the damaged interest alone, as opposed to general average.

## Business context

The ordinary cargo damage claim population.

## Data usage

Source tables: raw.eclipse_loss, published.loss_claims

Claims not identified as general average.

## Values from EDA

values_from_eda: true

Columns: raw.eclipse_loss.ClaimType, published.loss_claims.cause_of_loss_code
