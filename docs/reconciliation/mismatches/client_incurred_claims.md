# Mismatches: client_incurred_claims (authoritative)

Written by session 26 (wave d7, job run 247035117893071). Read-only SQL; counts only. Development data: build checks, not client results.

## Mismatch groups

None. All 220 control keys match `published.fact_claim_financial` on `incurred`, `paid` and `outstanding` with a maximum absolute difference of 0.00 (tolerance: max(1.0, 0.001 x control value)). 0 keys are control only and 0 are published only. Details and SQL: [../results.md](../results.md).

## Causes checked (none produced a mismatch)

| Possible cause | Check | Result |
|---|---|---|
| Quarantined rows | Row counts of the 6 transform quarantine tables | 0 everywhere except `eclipse_claim_attributes_quarantine`: 4 broker claim numbers (82 Eclipse movement rows; EUR, GBP, USD; policy inception years 2023 and 2024; none with general average text; 0 of them in `crb_we_di_uat.published.loss_claims`). Mapped through `client_party.global_party_id`, their 4 (client, year, currency) keys do exist in the control, yet the control matches the published fact exactly without them: the control does not include their amounts. Consistent with the Gate 1 decision `eclipse_unmatched_claims` = accept. |
| Unmatched joins | Null keys in the published fact | 0 null `client_party_id`, 0 null `underwriting_year`, 0 null `currency_code` over 224 rows. The transform-layer path gives the same 220 keys and totals, so the published joins lose and add nothing for this control. |
| Currency | Compared in native currency | The control is native; no FX applied on either side. 1 claim is split across 2 currencies and lands on 2 keys on both sides. |
| Timing against `as_of` | `valued_as_of` vs control `as_of_date` | Every published row has `valued_as_of` = 2026-12-10; every control row has `as_of_date` = 2026-12-10. |
| Rule choice | Gate 1 rules (underwriting year = year of inception; client = `loss_claims.client_party_id`) | Reproduce the control on 220 of 220 keys. |
| Expectation warning | `one_location_per_claim` (1 claim with 2 location labels) | Affects only `conveyance`, which is not a control key or measure. No effect on this control. |
| Data integrity | `incurred_gross - (paid + outstanding)` per published row | 0 rows differ by more than 0.01. |

## Rows involved

No rows are involved in a mismatch. The 4 quarantined Eclipse claims (82 movement rows) are the only rejected rows in the pipeline, and they are outside both the control and the published fact.
