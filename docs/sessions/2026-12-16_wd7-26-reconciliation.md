# Session 26 (wave d7): Reconcile against controls; Gate 2 review package

Job run 247035117893071, mode edit (allow_execute), continuation 0. Branch `genie-build-marine_lr_v2` confirmed. No Git commands that change state were run (read-only `rev-parse`/`status` only). Read-only SQL on serverless. SDK wheel 0.1.4 installed in the scratch session only to read `review_questions.schema.json` (`__version__` 0.1.4).

## Result

* Control `client_incurred_claims` (authoritative, the only control declared): 220 keys on both sides, **220 matched, 0 mismatched, 0 control only, 0 published only**, maximum absolute difference 0.00 on incurred, paid and outstanding (tolerance relative 0.001 / absolute 1.0, native currency). Totals: incurred 24,668,994.00, paid 24,598,994.00, outstanding 70,000.00 (raw, mixed currency) on both sides.
* Cross-check by a different path (transform layer `claim_financial` -> `claim` -> `policy`): same 220 keys, 0 difference.
* Published fact: 224 rows, 223 claims, 0 null key values, all `valued_as_of` = 2026-12-10 = control `as_of`; `incurred_gross = paid + outstanding` on every row.
* Expectation rejections equal the design: 4 dropped Eclipse claim numbers (82 movement rows) on `claim_in_published_model`, 1 warning on `one_location_per_claim`; all other quarantine tables 0 rows. Their 4 keys (via global party id) exist in the control, but the control matches exactly without them.
* Mismatch groups: none, so Gate 2 round 1 has no findings (`questions: []`); the reviewer only fills in `sign_off`.

## Files written

* `docs/reconciliation/results.md`: per-control summary, by currency and by underwriting year, expectation table, SQL.
* `docs/reconciliation/mismatches/client_incurred_claims.md`: causes checked (quarantine, joins, currency, timing, rule, warning, integrity), none produced a mismatch.
* `reviews/gate2-data/round-1/README.md`: evidence with anchors `#reconciliation`, `#expectations`.
* `reviews/gate2-data/round-1/questions.yaml`: gate `data`, round 1, no questions, `sign_off` all null.

## Checks

* `questions.yaml` validates against `review_questions.schema.json` (Draft 2020-12, format checker): pass. Negative test (bad answer enum, bad gate) rejected: validator works.
* Every answer and sign-off field null: pass.
* README anchors referenced in the sheet exist: pass.
* Every control has matched / mismatched / missing counts and SQL: pass.

## Decisions and notes

* Round 1 because no `reviews/gate2-data/round-*` existed.
* No finding was added for the quarantined Eclipse claims or the location warning: both are within the design's expectation and already decided at Gate 1 (`eclipse_unmatched_claims`). The wave gate asks for one finding per mismatch, and there are none.
* Numbers are build checks on development data, not client results.

## Requests

None.
