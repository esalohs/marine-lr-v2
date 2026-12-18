# Cross-view benchmark notes (session 10c, wave 6)

Run 929557016731074, job 622301735375313, task w6_session. Date checked: 2026-12-18.
SDK: genie_ontology_modeled_knowledge_sdk `__version__` 0.1.4 (wheel releases/0.1.4).
File: `docs/tuning/benchmark/cross_view.yml`, 44 questions (x-001 to x-044).

## Approach

* There is no join between the two metric views (both are fact grain), so every question computes each view in its own CTE and combines them on a shared dimension: Underwriting Year, Client Name, Client Party ID or Policy Number. Some questions instead filter the policy view with a `Policy Number IN (...)` subquery over the claim view.
* Every question has both `view:` tags, so all 44 count as cross-view in `benchmark.coverage`. The `type:` tags are spread across cross_view (16), filter (7), edge (7), breakdown (5), ratio (3), synonym (3) and time (3). I did not use `type:simple` because it is single-view by definition; groups A and B cover it.
* Measure and dimension tags are qualified `<view>.<name>`, because many names exist in both views.
* expected_sql uses the `${target_catalog}.${target_schema}` tokens. For execution I rendered them as crb_we_marine_uat.dev_ethan_lee_semantic_v2.
* Extra free tags: `kpi:loss_ratio` (x-002) and `persona:finance` (x-013, x-042).
* I read no agent instructions. Question wording was written to differ from measure display names. Synonym questions use GWP, year of account, LR, case reserves, settlement ratio, policy year and UW year.

## expected_sql execution (warehouse 5515d771ccfdc65c, read-only)

I ran every statement twice: once from the authoring session, and again after reading the saved YAML back with `load_questions`. The saved file matched what I authored (question, SQL and tags). Statement ids below are from the second run.

| id | state | rows | statement_id |
| --- | --- | --- | --- |
| x-001 | SUCCEEDED | 6 | 01f1fa8f-9be3-18b9-a385-0a6c1e572224 |
| x-002 | SUCCEEDED | 1 | 01f1fa8f-9cc3-1e23-b297-72d806fcdc99 |
| x-003 | SUCCEEDED | 6 | 01f1fa8f-9d50-16e5-82fd-5c4642fdd550 |
| x-004 | SUCCEEDED | 44 | 01f1fa8f-9e3c-1139-bb27-7b63f5748887 |
| x-005 | SUCCEEDED | 5 | 01f1fa8f-9f27-19bf-ad1f-e0224ff3344a |
| x-006 | SUCCEEDED | 1 | 01f1fa8f-9fff-1121-b932-f4aa7680377f |
| x-007 | SUCCEEDED | 1 | 01f1fa8f-a070-1318-a460-480b50d4e961 |
| x-008 | SUCCEEDED | 63 | 01f1fa8f-a0da-17a1-a0ad-bedbaab3a8c0 |
| x-009 | SUCCEEDED | 1 | 01f1fa8f-a152-1440-9ae3-3e8b3f0e9184 |
| x-010 | SUCCEEDED | 1 | 01f1fa8f-a1cb-1b84-9a86-cbcb60aa5090 |
| x-011 | SUCCEEDED | 6 | 01f1fa8f-a237-12cb-8ef6-8c7e2906666b |
| x-012 | SUCCEEDED | 6 | 01f1fa8f-a306-1fad-8436-52f486c99459 |
| x-013 | SUCCEEDED | 6 | 01f1fa8f-a36d-16e8-8438-f72c36f80bf5 |
| x-014 | SUCCEEDED | 6 | 01f1fa8f-a425-1555-8085-7623ac0fe6c4 |
| x-015 | SUCCEEDED | 44 | 01f1fa8f-a4e9-1138-b0dd-7de9703d081b |
| x-016 | SUCCEEDED | 1 | 01f1fa8f-a554-100a-93e2-d6c85f4f534b |
| x-017 | SUCCEEDED | 2 | 01f1fa8f-a5c2-1cd6-9a9f-a6e47ff1fa40 |
| x-018 | SUCCEEDED | 2 | 01f1fa8f-a640-155c-806a-65148514f3a9 |
| x-019 | SUCCEEDED | 6 | 01f1fa8f-a6a9-1973-9b65-5e9f0c0209db |
| x-020 | SUCCEEDED | 6 | 01f1fa8f-a717-1fb8-9078-8aba8fd09f21 |
| x-021 | SUCCEEDED | 6 | 01f1fa8f-a7e3-13af-9958-8a2ea2c721ff |
| x-022 | SUCCEEDED | 16 | 01f1fa8f-a84b-1981-9912-ea50aa246733 |
| x-023 | SUCCEEDED | 6 | 01f1fa8f-a90e-1c10-9174-8c2b71e18782 |
| x-024 | SUCCEEDED | 1 | 01f1fa8f-a976-1dc9-a774-d71834f538e8 |
| x-025 | SUCCEEDED | 1 | 01f1fa8f-a9e8-1bf2-add9-bf2847816015 |
| x-026 | SUCCEEDED | 2 | 01f1fa8f-aa99-1b1f-81ab-b54d5d722c21 |
| x-027 | SUCCEEDED | 2 | 01f1fa8f-ab1e-13e1-af67-84ba324f7f8f |
| x-028 | SUCCEEDED | 6 | 01f1fa8f-ab89-1315-97bd-42cfdcabec48 |
| x-029 | SUCCEEDED | 6 | 01f1fa8f-abf4-1071-84cc-f1a41fb73795 |
| x-030 | SUCCEEDED | 43 | 01f1fa8f-aca8-1ea6-9d48-91da6fce9b5a |
| x-031 | SUCCEEDED | 6 | 01f1fa8f-ad19-1db2-aa4c-5b1fa783d861 |
| x-032 | SUCCEEDED | 6 | 01f1fa8f-add0-1e89-ab13-64c81c7c7e38 |
| x-033 | SUCCEEDED | 6 | 01f1fa8f-ae38-1874-b37d-8ff390d60c2d |
| x-034 | SUCCEEDED | 5 | 01f1fa8f-ae96-1049-b42a-04e01c7d5505 |
| x-035 | SUCCEEDED | 1 | 01f1fa8f-aefc-1042-90cb-5fda959c8043 |
| x-036 | SUCCEEDED | 1 | 01f1fa8f-af58-1f38-891d-d6c4d59e7f22 |
| x-037 | SUCCEEDED | 1 | 01f1fa8f-afb3-1f46-a620-e41f68ff7592 |
| x-038 | SUCCEEDED | 6 | 01f1fa8f-b0c7-1250-945f-7150800001d3 |
| x-039 | SUCCEEDED | 42 | 01f1fa8f-b123-1265-8862-976ef97258f9 |
| x-040 | SUCCEEDED | 85 | 01f1fa8f-b1f5-1c42-a2b7-ae37ed1ac645 |
| x-041 | SUCCEEDED | 6 | 01f1fa8f-b264-1de7-bb7e-883d094b9246 |
| x-042 | SUCCEEDED | 6 | 01f1fa8f-b32b-126d-9785-8a13afc3796c |
| x-043 | SUCCEEDED | 6 | 01f1fa8f-b3ca-105e-bda9-1624e2a38a5a |
| x-044 | SUCCEEDED | 44 | 01f1fa8f-b443-153b-b186-503655a03be0 |

Result: 44/44 SUCCEEDED.

## benchmark.coverage

This file alone (`coverage(load_questions(cross_view.yml), metric_views/)`): 44 questions, all 44 cross-view (100%), 44 per view, and every measure and dimension of both views tagged. It reports 2 problems, both expected for a single file and owned by the combined set: "44 questions; need at least 100" and "question types not used: simple".

Combined set (group_a.yml 48 + group_b.yml 42 + cross_view.yml 44, read-only, as found on 2026-12-18): 134 questions, 0 duplicate ids, cross-view 44 (32.8%), claim_financials 92 and policy 86 per view. Types: breakdown 19, cross_view 16, edge 18, filter 22, ratio 15, simple 14, synonym 17, time 13. Result: `coverage: ok`. Sessions 10a and 10b may still change their files, so the wave gate should re-run this. The cross-view share stays at or above 25% as long as groups A and B together have no more than 132 questions.

## Data observations (for triage, not fixes)

* 2026 has written premium (1.0M) on the policy view but no claims. FULL OUTER JOINs keep it, and claim-side columns come back as 0 or NULL (x-036 tests this).
* General average is 92,000 USD in underwriting year 2023 on both views. In other years the policy view returns 0 and the claim view returns NULL (no GA rows). x-043 shows this.
* x-030: claim counts by Client Party ID agree between the policy totals and the claim detail (no non-zero differences).
* The conveyance-share measures (`Conveyance Share of Incurred Loss`, `Gross Incurred Loss All Conveyances (USD)`) are queried and tagged on the claim_financials view (x-040), where the Conveyance dimension exists.

## Suppressions

None.
