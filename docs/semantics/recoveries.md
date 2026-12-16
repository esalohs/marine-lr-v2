---
term: Recoveries
synonyms: [salvage and subrogation, recovered amount]
domain: marine_cargo_loss_ratio
subdomain: claims
related_terms: [Net Loss Ratio, Incurred Loss]
sources: ['https://content.naic.org/research/jir/hows-recovery-salvage-and-subrogation-property-liability-insurance-industry', 'https://www.casact.org/sites/default/files/2021-03/5_Friedland.pdf#page=335']
---
## Definition

Amounts recovered against claims, chiefly salvage (sale of damaged goods) and subrogation (recovery from a liable third party such as a carrier).

## Business context

Separates gross from net loss; subrogation against carriers is common in cargo.

## Data usage

Source tables: published.loss_claims_financial_detail, raw.eclipse_loss

sum(recovered_total); raw RecoverySalvage, RecoverySubrogation, RecoveryIndemnity, RecoveryEstimated (mostly 0 per column comments).
