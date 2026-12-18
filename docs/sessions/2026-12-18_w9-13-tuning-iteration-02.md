# Session 13, wave 9: tuning iteration 2 (MV-first)

Run 929557016731074, branch genie-build-marine_lr_v2 (head 5246184a, checked). Mode: edit.

## Done

* Triaged the not-re-inspected and provisional rows from plan 02 against iteration 1 eval details (tuning split only).
* Applied plan 02 as step 1 comments plus a step 5 revert in both metric view YAMLs (Client Party ID back to `source.client_party_id`; comments on Underwriting Year, Client Name, Average Claim Severity, Has Open Claim, Claim Conveyances, Outstanding Claim Reserve, Conveyance, Claim Status, Currency Code, FX Rate Date, Conveyance Share). `mv_yaml validate` exit 0; manifest.json unchanged.
* Deployed ontology-metric-views (dev). register_metric_views run 449994591515118 SUCCESS (smoke 2/2, cardinality 0 failed), started 04:50:32Z, after the YAML change.
* Eval run 01f1fa9eea361bf19efa9b018b2507fc (started 04:53:06Z): tuning 82/105 = 78.1% (+1.0 pp), holdout 24/29 = 82.8% (+6.9 pp). History entry 2 appended; iterations/02.md written; asymptote not reached (2 applied plans, needs 3).
* tuning_plan_02.md marked applied with an outcome for every row. tuning_plan_03.md written from fresh tuning-split triage.
* bundle validate --strict passes for ontology-metric-views and ontology-genie-agents. No agent change, so no agent redeploy (the space reads the metric views live).

## Findings

* Fixed 11, still failing 13, regressed 10.
* 8 regressions come from the plan 02 zero-fill wording (ratios, averages, original-currency amounts zero-filled where expected is NULL); plan 03 narrows it. b-032 likely regressed from the policy Outstanding redirect; plan 03 reverts it.
* Benchmark defect candidates (owner): x-006, x-007, x-010, x-027 (a column the question does not name is missing); x-022, x-042, x-041 (partial evidence: first 3 differing rows only); a-043 (flagged in plan 01, awaiting owner confirmation).

## Next

Iteration 3: apply plan 03 (step 1 only), re-register, eval, and finish the exhaustion record for b-035, x-005, x-009.
