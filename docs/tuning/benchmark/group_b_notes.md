# Benchmark notes: view group B (session 10b)

Build run 929557016731074, wave 6, 2026-12-18. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.4 (installed from the released wheel).

## View group

`ontology-metric-views/metric_views/manifest.json` lists 2 views by name; group B is the second half:

* `mv_marine_cargo_loss_ratio_policy` (16 measures, 7 dimensions)

Group A (`mv_marine_cargo_loss_ratio_claim_financials`) belongs to session 10a.

## Questions

`docs/tuning/benchmark/group_b.yml`: 42 single-view questions, ids `b-001` to `b-042`.

| type | count |
|---|---|
| simple | 6 |
| breakdown | 5 |
| time | 5 |
| filter | 7 |
| ratio | 7 |
| synonym | 7 |
| edge | 5 |

Edge cases come from the data: nil-claim policies (client `Unassigned`, null `Client Party ID`, null severity), the immature 2026 underwriting year (0 loss ratio, 2 policies), and recoveries of 0 (net equals gross).

## expected_sql runs

Each statement was rendered with `${target_catalog}` = `crb_we_marine_uat`, `${target_schema}` = `dev_ethan_lee_semantic_v2` (from `docs/registration/resolved_target.json`) and run read-only through the Statement Execution API on warehouse `5515d771ccfdc65c`.

| id | state | statement id |
|---|---|---|
| b-001 | SUCCEEDED | 01f1fa8e-82d9-1c52-a912-5618dc5b181c |
| b-002 | SUCCEEDED | 01f1fa8e-8404-1193-a27f-ed9260b57643 |
| b-003 | SUCCEEDED | 01f1fa8e-84c7-177c-9d38-902d423b2efe |
| b-004 | SUCCEEDED | 01f1fa8e-8589-1519-b032-7a66c46da3d2 |
| b-005 | SUCCEEDED | 01f1fa8e-8636-1019-8792-b7c8e5e0007f |
| b-006 | SUCCEEDED | 01f1fa8e-86cf-10fc-880f-db7d2ea32a3f |
| b-007 | SUCCEEDED | 01f1fa8e-878d-1fce-8f46-49adaf65c185 |
| b-008 | SUCCEEDED | 01f1fa8e-882f-1042-a56e-e0ad77876b2f |
| b-009 | SUCCEEDED | 01f1fa8e-88b8-1742-b9d6-ad7f93b88ea5 |
| b-010 | SUCCEEDED | 01f1fa8e-8955-1c25-8db5-781ec2a41837 |
| b-011 | SUCCEEDED | 01f1fa8e-89da-14a4-9aac-b102d9770108 |
| b-012 | SUCCEEDED | 01f1fa8e-8a62-10af-90a7-973e745cf7b5 |
| b-013 | SUCCEEDED | 01f1fa8e-8aef-1da3-9d48-9bf154c53c59 |
| b-014 | SUCCEEDED | 01f1fa8e-8b6a-12f4-9d2f-53e2bc03f3d2 |
| b-015 | SUCCEEDED | 01f1fa8e-8bed-1a6b-af41-6d6f5dc4bd95 |
| b-016 | SUCCEEDED | 01f1fa8e-8c61-167a-a929-bf8d8be3d89b |
| b-017 | SUCCEEDED | 01f1fa8e-8cd6-1016-9973-339db45f093a |
| b-018 | SUCCEEDED | 01f1fa8e-8d93-130f-a26d-6c44a0ffd548 |
| b-019 | SUCCEEDED | 01f1fa8e-8e0d-1b1a-bbdf-cdfa77ccb439 |
| b-020 | SUCCEEDED | 01f1fa8e-8eb5-10f0-a2d6-61e4aef91e44 |
| b-021 | SUCCEEDED | 01f1fa8e-8f4f-121e-bf34-1402a7990ddc |
| b-022 | SUCCEEDED | 01f1fa8e-9015-1670-8c18-b30aea41f196 |
| b-023 | SUCCEEDED | 01f1fa8e-90a9-1abc-b480-20226d99d452 |
| b-024 | SUCCEEDED | 01f1fa8e-9120-1f20-8661-b8b168f64036 |
| b-025 | SUCCEEDED | 01f1fa8e-91b2-101f-a767-1b781d750194 |
| b-026 | SUCCEEDED | 01f1fa8e-9245-1245-9808-e28e5376c65e |
| b-027 | SUCCEEDED | 01f1fa8e-92b4-185d-bc1a-877be7163add |
| b-028 | SUCCEEDED | 01f1fa8e-932e-1123-85d6-e1e2925b4eb4 |
| b-029 | SUCCEEDED | 01f1fa8e-93b0-1086-bdf4-c7a8db326493 |
| b-030 | SUCCEEDED | 01f1fa8e-9420-1039-94a0-828ec4111989 |
| b-031 | SUCCEEDED | 01f1fa8e-9494-1d7b-9348-def6b5cb723d |
| b-032 | SUCCEEDED | 01f1fa8e-950b-17df-a8d0-4af2c34be826 |
| b-033 | SUCCEEDED | 01f1fa8e-959c-1a4d-8dfc-abb414129a2c |
| b-034 | SUCCEEDED | 01f1fa8e-9611-17bb-98d8-51e351e2f451 |
| b-035 | SUCCEEDED | 01f1fa8e-9691-179a-b0c0-6cf56058e0c4 |
| b-036 | SUCCEEDED | 01f1fa8e-9701-14f1-99c4-fa2e44622e9c |
| b-037 | SUCCEEDED | 01f1fa8e-9773-16e3-ac7c-22b82f7e42b4 |
| b-038 | SUCCEEDED | 01f1fa8e-a52b-1b02-b789-2005a353b9fe |
| b-039 | SUCCEEDED | 01f1fa8e-9859-1aef-be92-783c5f1086a5 |
| b-040 | SUCCEEDED | 01f1fa8e-98d5-1f78-bf28-57e4b2021aa5 |
| b-041 | SUCCEEDED | 01f1fa8e-9940-145c-a9c8-94a90abe536e |
| b-042 | SUCCEEDED | 01f1fa8e-99b9-1a69-bc5f-962502297755 |

42 of 42 SUCCEEDED. Sanity check: b-003 overall loss ratio 0.185544 matches the value recorded in `docs/registration/registration_results.md`.

## Coverage (this file only)

`benchmark.coverage(load_questions(group_b.yml), [both metric view YAMLs])`:

* `mv_marine_cargo_loss_ratio_policy`: 42 questions (minimum 12); all 16 measures and all 7 dimensions tagged at least once.
* Problems reported, all expected for one file of the combined set and owned by other sessions: 42 questions (need 100 combined), `mv_marine_cargo_loss_ratio_claim_financials` has 0 questions and untagged measures/dimensions (session 10a), cross-view share 0% and type `cross_view` unused (session 10c).

The wave gate checks the combined set. For 100 combined questions, 10a + 10c need at least 58 more; 25% cross-view needs at least 28 cross-view questions if 10a writes 40 (x >= 0.25 * (82 + x)).
