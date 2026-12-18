# Session 10b (wave 6): Benchmark questions, view group B

Build run 929557016731074, branch `genie-build-marine_lr_v2` (checked read-only via the Repos API). Mode `edit`, `allow_execute`. Skill `ontology-tuning` loaded by name. SDK 0.1.4 installed from the released wheel (the `%pip` magic failed under the serverless pip constraints; a plain `pip install` of the same wheel succeeded).

## What was done

* Group B = second half of `metric_views/manifest.json` by name = `mv_marine_cargo_loss_ratio_policy` (16 measures, 7 dimensions).
* Wrote `docs/tuning/benchmark/group_b.yml`: 42 single-view questions `b-001`..`b-042`, tokenized `MEASURE()` SQL over `${target_catalog}.${target_schema}`. Types: simple 6, breakdown 5, time 5, filter 7, ratio 7, synonym 7, edge 5.
* Rendered and ran every `expected_sql` read-only on warehouse `5515d771ccfdc65c` (Statement Execution API): 42 of 42 SUCCEEDED. Ids, states and statement ids are in `docs/tuning/benchmark/group_b_notes.md`.
* Reloaded the committed file with `benchmark.load_questions` and compared it with the questions that were run: identical ids, text, SQL and tags.

## Checks

| check | result |
|---|---|
| expected_sql runs (42) | pass: 42 SUCCEEDED |
| load_questions on group_b.yml | pass |
| coverage, policy view | pass: 42 questions (>= 12), 16/16 measures and 7/7 dimensions tagged |
| coverage, combined set | not checked here; the wave gate checks it over all three files |

Coverage on this file alone reports only problems owned by the other sessions: fewer than 100 questions, claim financials view untagged (10a), no cross-view questions (10c).

## Decisions and assumptions

* I did not read the agent files (plan 10: never read agent instructions), so the wording was not compared with the agent's `sample_questions`.
* Replaced a draft question (largest gross-minus-net gap by year) with b-038 (gross and net side by side by year), because recoveries are 0 and the draft had a tie with no single answer.
* b-035 (severity of nil-claim policies) has an expected result of NULL, and b-036 (2026 loss ratio) an expected result of 0. Both are deliberate edge cases.

## Requests

None. 10a and 10c need to write at least 58 more questions between them; with 10a at 40, 10c needs at least 28 cross-view questions.
