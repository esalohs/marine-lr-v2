# Benchmark notes: view group A (session 10a)

Build run 929557016731074, wave 6. Date checked: 2026-12-18. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.4 (released wheel).

* View group A = first half of `ontology-metric-views/metric_views/manifest.json` by name (2 entries): `mv_marine_cargo_loss_ratio_claim_financials`.
* File: `docs/tuning/benchmark/group_a.yml`, 48 single-view questions, ids `a-001` to `a-048`.
* Tokens rendered for the check with `docs/registration/resolved_target.json` (target catalog/schema of the dev target); committed SQL stays tokenized.
* Every `expected_sql` ran read-only through the Statement Execution API on the target's warehouse (from `resolved_target.json`).

## Statement states

| id | state | statement_id | rows |
|---|---|---|---|
| a-001 | SUCCEEDED | 01f1fa8e-85ba-1fca-9939-9002f4a08aca | 1 |
| a-002 | SUCCEEDED | 01f1fa8e-8675-1235-b314-1cecb37847dd | 1 |
| a-003 | SUCCEEDED | 01f1fa8e-86fe-104a-a07c-f404fa741869 | 1 |
| a-004 | SUCCEEDED | 01f1fa8e-87ab-181a-ba32-0df04f895089 | 1 |
| a-005 | SUCCEEDED | 01f1fa8e-8850-1e04-b2aa-70eb9e473310 | 1 |
| a-006 | SUCCEEDED | 01f1fa8e-88f3-1794-b033-5ce7cb8b8930 | 1 |
| a-007 | SUCCEEDED | 01f1fa8e-89ce-1bc2-8885-feb2cbc0a463 | 1 |
| a-008 | SUCCEEDED | 01f1fa8e-8a53-15a2-a315-bb11f3406b33 | 1 |
| a-009 | SUCCEEDED | 01f1fa8e-8ae0-1c13-b3b6-209648a9f214 | 2 |
| a-010 | SUCCEEDED | 01f1fa8e-8b50-1d63-990a-17088e0306cd | 2 |
| a-011 | SUCCEEDED | 01f1fa8e-8bcb-19f1-873f-81e3b653c374 | 10 |
| a-012 | SUCCEEDED | 01f1fa8e-8c5a-1a4c-acc3-5b9e70a0bb3e | 3 |
| a-013 | SUCCEEDED | 01f1fa8e-8ccb-1e20-a3b7-bbdcf63f17a8 | 3 |
| a-014 | SUCCEEDED | 01f1fa8e-8d3f-134e-b053-25543076ccd0 | 3 |
| a-015 | SUCCEEDED | 01f1fa8e-8db3-1c59-841c-036e0b08b069 | 3 |
| a-016 | SUCCEEDED | 01f1fa8e-8e29-13fb-a7a4-51b4a625e39e | 1 |
| a-017 | SUCCEEDED | 01f1fa8e-8ea5-1ff4-8139-76c0ca55b2b8 | 1 |
| a-018 | SUCCEEDED | 01f1fa8e-8f1b-1b51-a236-2a46e52a0cff | 2 |
| a-019 | SUCCEEDED | 01f1fa8e-8f8a-1a49-99a7-aa31d3d66b23 | 5 |
| a-020 | SUCCEEDED | 01f1fa8e-8fff-1f30-b556-723edce13489 | 5 |
| a-021 | SUCCEEDED | 01f1fa8e-9079-1414-a617-b25674b3bad1 | 1 |
| a-022 | SUCCEEDED | 01f1fa8e-90e5-1e42-9f72-14a1cfdfee5d | 5 |
| a-023 | SUCCEEDED | 01f1fa8e-9150-10e1-9590-8c1ba0fad7a1 | 6 |
| a-024 | SUCCEEDED | 01f1fa8e-91c4-1555-8b74-9965fe92c76f | 1 |
| a-025 | SUCCEEDED | 01f1fa8e-922e-1a41-94f7-aa1d57916155 | 5 |
| a-026 | SUCCEEDED | 01f1fa8e-929a-154e-ae75-6a2ce6d551db | 2 |
| a-027 | SUCCEEDED | 01f1fa8e-9357-153f-a041-a74662d6e759 | 2 |
| a-028 | SUCCEEDED | 01f1fa8e-9402-1ebe-8259-2981ed455c3c | 2 |
| a-029 | SUCCEEDED | 01f1fa8e-946b-14e9-a094-87942f1d50d5 | 1 |
| a-030 | SUCCEEDED | 01f1fa8e-94d3-155a-89b0-6c268ce03d01 | 2 |
| a-031 | SUCCEEDED | 01f1fa8e-953e-1670-8ef0-bd78a081246a | 2 |
| a-032 | SUCCEEDED | 01f1fa8e-95ac-1faf-8fad-a341f7c904d5 | 43 |
| a-033 | SUCCEEDED | 01f1fa8e-9640-1fb9-86e3-1bee4aff79b7 | 5 |
| a-034 | SUCCEEDED | 01f1fa8e-96b7-10a9-8151-f63b303a2938 | 2 |
| a-035 | SUCCEEDED | 01f1fa8e-9723-1c0d-9288-f8725c045f9f | 1 |
| a-036 | SUCCEEDED | 01f1fa8e-97b1-1557-b9b5-7b63ec7cd841 | 1 |
| a-037 | SUCCEEDED | 01f1fa8e-9823-14ac-ba77-459b53807f83 | 1 |
| a-038 | SUCCEEDED | 01f1fa8e-98ac-1c5b-94c7-cd62d1b0fd34 | 1 |
| a-039 | SUCCEEDED | 01f1fa8e-9917-1f67-85ef-3f51871d6425 | 1 |
| a-040 | SUCCEEDED | 01f1fa8e-999b-1246-ae92-b297d3b9f15d | 1 |
| a-041 | SUCCEEDED | 01f1fa8e-9a0e-1e7c-8df1-8174badede7d | 1 |
| a-042 | SUCCEEDED | 01f1fa8e-9a78-1eef-a1d6-acf6e773bdec | 1 |
| a-043 | SUCCEEDED | 01f1fa8e-9ae3-156c-ae30-b5b75e1c79b1 | 1 |
| a-044 | SUCCEEDED | 01f1fa8e-9b4f-142a-bbab-a06ba8faff20 | 5 |
| a-045 | SUCCEEDED | 01f1fa8e-9bc5-1fdb-b0be-513792e9e347 | 2 |
| a-046 | SUCCEEDED | 01f1fa8e-9c31-12c6-8a47-38a0d6524301 | 1 |
| a-047 | SUCCEEDED | 01f1fa8e-9ca0-111c-b118-f9a3306efb1c | 6 |
| a-048 | SUCCEEDED | 01f1fa8e-9d06-1f7a-9990-a08c88229456 | 1 |

48 of 48 SUCCEEDED.

## Coverage (this file only)

`benchmark.coverage(load_questions('group_a.yml'), [mv_marine_cargo_loss_ratio_claim_financials.yml])`:

* total 48; per view: `mv_marine_cargo_loss_ratio_claim_financials` 48 (>= 12).
* Measures tagged: 18 of 18. Dimensions tagged: 12 of 12.
* Type mix: simple 8, breakdown 9, time 5, filter 8, ratio 5, synonym 7, edge 6.
* Problems reported, expected at file level and checked by the wave gate on the combined set: `48 questions; need at least 100`, `cross-view share 0.0%`, `question types not used: cross_view` (cross-view questions are session 10c's file).

## Expectation notes

* a-033 (GA incurred by year): years without general average claims return NULL (FILTER sum over no rows).
* a-043: original-currency total over mixed currencies is NULL by design (Gate 1 decision original_currency_loss_ratio).
* a-046: no open EUR claims, so the expected result is NULL.
* a-011: top 10 by gross incurred; ties at rank 10 could make the row set ambiguous.
* Recoveries are 0 on every claim (a-017, a-044, a-048), so net equals gross incurred (a-006, a-045).
