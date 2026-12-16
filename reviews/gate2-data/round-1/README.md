# Gate 2 (data) — round 1

Build job run 247035117893071, session 26 (wave d7), 2026-12-16. Answer sheet: [questions.yaml](questions.yaml). Development data: the numbers below are build checks, not client results.

## What was checked

The published tables built by pipeline `[dev ethan_lee] marine_lr_v2_pipeline` (update `030c6c70-6ac7-4d92-9e87-8c4b3b39c5e3`, COMPLETED) in `crb_we_marine_uat.dev_ethan_lee_published_v2` were compared to every reconciliation control declared in `project.yaml`, by key, within the control's tolerance. Full results and SQL: [docs/reconciliation/results.md](../../../docs/reconciliation/results.md). Cause analysis: [docs/reconciliation/mismatches/client_incurred_claims.md](../../../docs/reconciliation/mismatches/client_incurred_claims.md).

## Reconciliation

<a id="reconciliation"></a>

| Control | Authority | Keys | Matched | Mismatched | Control only | Published only | Within tolerance |
|---|---|---|---|---|---|---|---|
| client_incurred_claims | authoritative | 220 | 220 | 0 | 0 | 0 | yes |

* Keys: `client_id`, `underwriting_year`, `currency_code`. Measures: `incurred`, `paid`, `outstanding` (native currency). Tolerance: relative 0.001, absolute 1.0.
* Totals (native, raw sum across currencies) are identical on both sides: incurred 24,668,994.00, paid 24,598,994.00, outstanding 70,000.00. Per currency: EUR 1,225,526.00 / GBP 1,683,995.00 / USD 21,759,473.00 incurred.
* Valuation: every published row is valued as of 2026-12-10, the control's `as_of`.
* An independent comparison from the transform layer gives the same 220 keys with 0 difference.

There are no mismatch groups on the authoritative control, so this round has no reconciliation finding.

## Expectation rejections

<a id="expectations"></a>

| expectation | action | design expected | actual |
|---|---|---|---|
| `claim_in_published_model` (eclipse_claim_attributes) | drop | 4 claim numbers | 4 (82 Eclipse movement rows, in `transform.eclipse_claim_attributes_quarantine`) |
| `one_location_per_claim` (eclipse_claim_attributes) | warn | 1 claim | 1 |
| all other expectations | | 0 | 0 |

No rejection is above the design's expectation (both are covered by Gate 1 decisions `eclipse_unmatched_claims` and the design note on location labels), so this round has no expectation finding. The 4 dropped claims are not in the control either: the control reproduces exactly without them.

## What you are asked to do

`questions.yaml` has no open questions in this round. Review the evidence above and fill in `sign_off`: `approve: true` to proceed to the semantic layer, or `approve: false` with a `comment` to ask for another round.
