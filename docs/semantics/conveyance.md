---
term: Conveyance
synonyms: [vessel, voyage, means of carriage, location]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Open Cover, Loss Ratio]
sources: ['https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=19', 'https://iumi.com/wp-content/uploads/2025/01/Guide_to_Marine_Cargo_Insurance.pdf#page=66']
---
## Definition

The means of carriage of a shipment; cargo limits attach per conveyance.

## Business context

Marine cargo claims are grouped by conveyance (vessel and voyage, or location for storage) rather than by occurrence.

## Data usage

Source tables: raw.eclipse_loss, published.loss_claims, published.claims_stats_claim_lines

LocationName / DetailedLossLocation (e.g. route or storage place), risk_location_id, location; no vessel or voyage identifier in the metadata.
