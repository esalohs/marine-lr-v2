%md
# Owner acceptance: tuning curve, marine_cargo_loss_ratio agent

* Date: 2026-12-18
* Accepted by: Ethan Lee (ethan.lee@databricks.com), project owner
* Build run: 929557016731074, wave 13 (session 17)
* Genie space: 01f1fa8cf5da18bc8adb48cb692ec77e

## Asymptote output accepted

`benchmark.asymptote` after iteration 6:

{"reached": false, "reason": "tuning accuracy still improving: last 2 deltas [2.8572, -2.8572] pp (each must be < 1.0); 6 tuning plans applied without reaching the asymptote", "fix_iterations": 6, "last_deltas_pp": [2.8572, -2.8572], "holdout_gap_pp": 0.0, "exhausted": true}

## Curve accepted

| Iteration | Tuning | Holdout |
|---|---|---|
| 0 baseline | 78/105 = 74.3% | 23/29 = 79.3% |
| 3 | 94/105 = 89.5% | 24/29 = 82.8% |
| 4 | 92/105 = 87.6% | 23/29 = 79.3% |
| 5 | 95/105 = 90.5% | 23/29 = 79.3% |
| 6 | 92/105 = 87.6% | 24/29 = 82.8% |

## Why I accept it

* The curve is flat, not still rising. Since iteration 3, tuning accuracy has moved between 87.6% and 90.5% (+/- 3 questions of 105), going up and down with no trend. That is run-to-run variation of the Genie agent on the same metric views. The < 1.0 pp rule needs two runs in a row to differ by at most 1 question out of 105, which this variation will not meet.
* There is no overfitting: the holdout is at its best (82.8%) and the gap to tuning is 0.0 pp.
* The metric view changes are used up. Session 17 reports that the remaining 13 tuning-split failures are benchmark defect candidates or run-to-run variation, not missing semantics. All 20 changes were in the metric view layer; no agent instructions or example SQL were added.
* Running more tuning iterations would not change the curve. Owner decisions on the benchmark would (open items below).

## Open items, deferred (not blocking this acceptance)

* 0 vs NULL convention for "no value" results (x-003).
* Which view answers outstanding reserve by underwriting year: claim detail or policy totals (a-022 vs b-032, also x-032).
* Whether unrequested extra columns count as misses (x-006, x-007, x-009, x-010, x-027, x-036, x-041, b-014).

To be settled with the business owner before a production release; settling them may change the benchmark and need a new baseline.