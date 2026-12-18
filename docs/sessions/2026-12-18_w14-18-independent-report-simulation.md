# Session 18 — Wave 14 — Independent Report Simulation

Run 232485549581409 (job 622301735375313, task w14_session), branch genie-build-marine_lr_v2 (head a15d0dd, checked read-only with `git rev-parse`). Mode edit, continuation 0. Status: pass.

## Independence statement

No file under `docs/tuning/` and no agent instructions (geniespace.json / agent instruction text) were read in this session. Personas, questions and ground truth were written only from docs/research, docs/semantics, docs/data_profiles, docs/inputs_report.md, docs/design/pipeline_design.md, reviews/decisions.yaml and docs/deployment/deployment_results.md (space id only). The dependency status file 17.json was opened only to confirm session 17 status = pass; its contents were not used.

## Changes

* `docs/evaluation/personas.md` — 4 report personas (9, 8, 8, 8 turns) and the pre-registered grading rule.
* `docs/evaluation/ground_truth/_base.sql` — shared CTE over the source tables in `crb_we_di_uat` (published.loss_claims, loss_claims_financial_detail, claim_policy; raw.pas_policy, client_party, fx_rates, eclipse_loss).
* `docs/evaluation/ground_truth/r1_underwriting_year_review.sql`, `r2_client_review.sql`, `r3_currency_claims.sql`, `r4_conveyance_general_average.sql` — one final SELECT per turn with statement id, state and expected result.
* `docs/evaluation/report_simulation_results.md` — timeline, per-turn grades, per-report and overall scores, findings.

## Checks

* ground_truth: pass — 33/33 statements SUCCEEDED on warehouse 5515d771ccfdc65c (run 13:25:41Z); files written 13:26:37Z–13:27:52Z, all before the Genie conversations started at 13:29:06Z (verified from workspace modified_at). Base totals reconcile to design: incurred USD 25,233,969.99, premium 136,000,000 over 219 policies, 223 claims.
* report_simulation: pass — 4 reports, each one Genie conversation on space 01f1fa8cf5da18bc8adb48cb692ec77e, all 33 messages COMPLETED. Scores: r1 100%, r2 87.5%, r3 100%, r4 100%; overall 97.0% (32 pass, 1 fail). Results file re-read and its 33 grade rows matched the computed grades.

## Problems, root causes, decisions

* Two ground-truth drafts were fixed before writing: r2-t02 failed with PARSE_SYNTAX_ERROR (nested WITH after the base CTE; rewritten as subqueries), r3-t08 summed native recoveries labelled USD (rewritten to USD; value 0 either way).
* Decision: one ground-truth `.sql` per report (turn-delimited) plus a shared base CTE, instead of one file per turn; each turn's statement id and state are recorded inline.
* r2-t06 fail: Genie did not use `client_party.is_broker_office` for the broker-office question (ground truth 0). Backlog item recorded in the results file.
* Observation: the opening answer description of each new conversation restated an unrelated 'top 5 clients by loss ratio' request while SQL/results were correct. Backlog item recorded.
* Overall score is above 80%, so no below-target backlog item is needed.

## Requests

None. No deploys, no Git writes, no writes outside docs/evaluation/ (plus this summary and the status file). No suppressions.
