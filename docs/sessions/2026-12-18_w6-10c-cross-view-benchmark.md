# Session 10c (wave 6): cross-view benchmark questions

Date: 2026-12-18. Run 929557016731074, job 622301735375313, task w6_session, continuation 0. Mode: edit. Branch: genie-build-marine_lr_v2 (clean at start).

## What changed

* `docs/tuning/benchmark/cross_view.yml`: 44 questions (x-001 to x-044). Each one spans mv_marine_cargo_loss_ratio_policy and mv_marine_cargo_loss_ratio_claim_financials, combined per view on shared dimensions. expected_sql is tokenized.
* `docs/tuning/benchmark/cross_view_notes.md`: approach, the state and statement id of every expected_sql, coverage results, and data observations.

## Checks

* expected_sql_runs: pass. 44/44 SUCCEEDED on warehouse 5515d771ccfdc65c (rendered to crb_we_marine_uat.dev_ethan_lee_semantic_v2). I re-ran them from the saved file after reading it back with load_questions, and the saved content matched what I authored.
* benchmark_coverage (this file only): every measure and dimension of both views is tagged and 100% is cross-view. There are 2 expected problems, owned by the combined set: fewer than 100 questions, and no `simple` type.
* benchmark_coverage (combined set group_a + group_b + cross_view, as found): ok. 134 questions, cross-view 32.8%, 92 and 86 per view.
* SDK `__version__` 0.1.4.

## Assumptions

* `type:simple` is left to groups A and B, because simple questions are single-view.
* The wave gate should re-run combined coverage, since 10a and 10b may still be editing. The cross-view share holds at 25% or more if groups A and B together have no more than 132 questions.

## Not done

No git, no deploy, no Genie runs, no agent instructions read. No suppressions.
