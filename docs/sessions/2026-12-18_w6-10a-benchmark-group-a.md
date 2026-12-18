# Session 10a (wave 6): Benchmark Questions, View Group A

Build run 929557016731074, branch `genie-build-marine_lr_v2` (verified read-only on the Git folder). Mode edit + allow_execute. SDK 0.1.4 from the released wheel (`__version__` 0.1.4). Skill `ontology-tuning` loaded by name. No Git commands, no deploys, agent files not read.

## What was done
1. View group A = first half of `ontology-metric-views/metric_views/manifest.json` by name (2 entries): `mv_marine_cargo_loss_ratio_claim_financials` (18 measures, 12 dimensions).
2. Profiled dimension values on the registered view (underwriting years 2021-2025, 2 conveyances, currencies USD/GBP/EUR, valuation date 2026-12-10, FX rate date 2026-11-30) to write grounded filter questions.
3. Wrote `docs/tuning/benchmark/group_a.yml`: 48 single-view questions `a-001`..`a-048`, tokenized `MEASURE()` SQL, tags per the `benchmark.Question` schema.
4. Ran every `expected_sql` read-only (tokens rendered from `docs/registration/resolved_target.json`) through the Statement Execution API: 48 of 48 SUCCEEDED. Statement ids in `group_a_notes.md`.
5. Ran `benchmark.coverage` on this file.

## Checks
| check | result |
|---|---|
| expected_sql runs (48/48 SUCCEEDED) | pass |
| file reloads via `benchmark.load_questions` and equals the authored set | pass |
| coverage, per-file: 48 questions on the view (>= 12), 18/18 measures, 12/12 dimensions tagged | pass |
| coverage, combined-set rules (>= 100 questions, >= 25% cross-view, type cross_view used) | not applicable per file; the wave gate checks them over all three files |

## Notes for other sessions
* 10c: cross-view questions must make up at least 25% of the combined set (group A has 48).
* Data facts that shape expectations: recoveries are 0 everywhere (net = gross); only one general average claim; accident year equals underwriting year; original-currency measures are NULL over mixed currencies.
* No requests.
