# Tuning plan 04

From iteration 3 eval run `01f1faa5ee2d1961a18ea6879e289a5c` (started 2026-12-18T05:43:19Z): tuning 94/105 = 89.5%, holdout 24/29 = 82.8%. Only tuning-split failures are triaged; holdout is read as numbers only. Benchmark frozen. 11 tuning failures: 7 carried over from plan 03 and 4 regressed in iteration 3. `benchmark.asymptote`: not reached (3 plans applied; last deltas 0.95, 11.43 pp; holdout gap 0.0 pp), so iteration 4 runs.

Evidence: eval result details (generated and expected SQL plus all result rows) for every tuning failure in iteration 3.

MV-first: both tuning actions are ladder step 1 (comment). No agent instruction or example SQL is proposed. 9 of the 11 failures are benchmark defects or candidates and are not tuned; if they stay, the curve flattens and the stop rule can be reached.

## mv_marine_cargo_loss_ratio_policy

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| x-005 | Filter / edge | 1 (exhaustion record) | Plan 03 LIMIT comment followed (5 rows), but four clients tie at 2,500,000 premium; expected breaks ties by client name (ORDER BY premium DESC, client_name). Add to the `Written Premium (USD)` and `Client Name` comments: for top N, break ties by `Client Name` ascending (ORDER BY the measure DESC, `Client Name` LIMIT N). Same sentence in the claim view `Client Name` comment. | x-005 passes; b-0xx top-client questions keep passing | applied | x-005 passes in iteration 4 (eval 01f1faac0d841024a4404e61fc0adc31); no top-client question regressed |
| x-009, x-007, x-010 | Benchmark defect candidate | none | All shared values match; the only difference is a column the question does not name (Policy Count, GA incurred, Policy Count). | none (not tuned) | applied | not tuned; see iterations/04.md for its iteration 4 result |
| x-036 | Benchmark defect candidate | none | Loss ratio and claim count match; expected adds written premium (not asked). | none (not tuned) | applied | not tuned; see iterations/04.md for its iteration 4 result |

## mv_marine_cargo_loss_ratio_claim_financials

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-046 | Filter / edge | 1 | Regressed: the agent wraps `Average Claim Severity (USD)` in COALESCE(..., 0) for open EUR claims (none exist); expected NULL. The claim view severity comment has no NULL rule. Add: NULL when no claims match the filter; return the measure as is, never COALESCE to 0. | a-046 passes; other severity questions keep passing | applied | a-046 passes; b-035 (policy view severity, no NULL rule there) regressed, so plan 05 extends the rule to the policy view |
| x-027, x-041 | Benchmark defect candidate | none | All shared values match on every row; only unrequested columns are missing (open claim count; policy and detail recoveries). | none (not tuned) | applied | not tuned; see iterations/04.md for its iteration 4 result |

## benchmark (owner)

| Question | Category | Ladder step | Evidence | Expected effect | Status | Outcome |
|---|---|---|---|---|---|---|
| a-043 | Benchmark defect | none | Unchanged from plan 01: the expectation sums original currency across currencies. | none (not tuned) | applied | not tuned; see iterations/04.md for its iteration 4 result |
| x-003 | Benchmark defect candidate | none | Conflicting convention: x-003 expects 2026 route incurred zero-filled to 0, while x-022, x-041, x-042, x-043 expect NULL for claim-detail amounts in a year with no claims. The metric views follow the NULL convention (plan 03). Owner to pick one convention. | none (not tuned) | applied | not tuned; see iterations/04.md for its iteration 4 result |
| a-022 | Benchmark defect candidate | none | Conflicting view: a-022 (OS trend by UW year) expects the claim view (5 rows, no 2026); b-032 (OS by UW year) expects the policy view (6 rows). Values agree on 2021-2025. Owner to pick one. | none (not tuned) | applied | not tuned; see iterations/04.md for its iteration 4 result |

## Exhaustion record

```json
{"question_id": "x-005", "category": "Filter / edge",
 "tried": [{"step": 1, "iteration": 2, "result": "still failing (RANK used; comment in policy view only)"},
           {"step": 1, "iteration": 3, "result": "LIMIT followed; still failing on tie-break"},
           {"step": 1, "iteration": 4, "result": "passes (tie-break comment followed); closed"}]}
```

* b-035 closed in iteration 3 (passes). x-009 closed in iteration 3 (values right; column-only difference).
* A step 9 instruction for x-005 is allowed only if it still fails after the plan 04 tie-break comment, and steps 2-8 are recorded as not applicable (no synonym, format, expression, measure, join or glossary gap: the measure and route are right).

## Totals

11 tuning-split failures: Filter / edge 2 (x-005, a-046), Benchmark defect candidate 8 (x-003, a-022, x-007, x-009, x-010, x-027, x-036, x-041), Benchmark defect 1 (a-043).
