# Tuning iteration 0: baseline

| Metric | Value |
|---|---|
| Eval run | 01f1fa91d4e51add943fade8660a4bbc |
| Started | 2026-12-18T03:19:27.342078+00:00 |
| Tuning accuracy | 74.3% (78/105) |
| Holdout accuracy | 79.3% (23/29) |
| Next plan | docs/tuning/tuning_plan_01.md |
| Asymptote reached | no |
| Stop rule | 0 tuning plan(s) applied; the stop rule needs at least 3 |
| Last deltas (pp) | [] |
| Holdout gap (pp) | 0.0 |

## Changes

_None._

## Tuning failures

Holdout failures are not listed.

| ID | Question | SQL succeeded | Unit mismatch | Needs review | Error |
|---|---|---|---|---|---|
| x-027 | For the claims that are still open, when do their policies expire and how much is reserved on each? | yes | no | no |  |
| x-003 | By underwriting year, put written premium beside the incurred losses on the Canada to Finland route. | yes | no | no |  |
| x-009 | For policies with at least one claim on the Canada to Finland voyage, what's the total premium and the incurred loss ... | yes | no | no |  |
| x-005 | Take our five biggest clients by premium: how many claims did each of them have in sterling? | yes | no | no |  |
| x-041 | By underwriting year, compare net incurred from the policy totals with net incurred from the claim detail, and show n... | yes | no | no |  |
| x-022 | Show outstanding reserves in each original claim currency by underwriting year, next to the written premium for that ... | yes | no | no |  |
| x-004 | For every client, how much premium have we written and how many of their claims are still open? | yes | no | no |  |
| a-046 | What is the average claim severity in USD for open EUR claims? | yes | no | no |  |
| a-032 | What is the average claim size for each assured? | yes | no | no |  |
| x-031 | What's our GWP and the count of open claims by year of account? | yes | no | no |  |
| x-025 | Which FX rate date were the claims converted at, and what are total premium and incurred in USD on that basis? | yes | no | no |  |
| a-044 | How much have we recovered in USD in each underwriting year? | yes | no | no |  |
| x-029 | By year of loss, show incurred loss next to the premium written in the matching underwriting year. | yes | no | no |  |
| b-014 | What is the loss ratio for each client party id? | yes | no | no |  |
| a-043 | What is the total gross incurred loss in original currency across all claims, without splitting by currency? | no | no | no |  |
| x-010 | Same question for the storage risk: policies with a claim at Fictional Harbour Terminal, what premium and loss ratio ... | yes | no | no |  |
| x-040 | For each client, show the loss ratio and what share of their incurred falls on each conveyance. | yes | no | no |  |
| x-036 | For policies written in 2026, what's the loss ratio so far and how many claims show up in the claim detail? | yes | no | no |  |
| x-042 | Per underwriting year, show paid and outstanding from the policy totals beside paid and outstanding from the claim de... | yes | no | no |  |
| x-033 | Give me the settlement ratio next to the loss ratio for each UW year. | yes | no | no |  |
| x-038 | By underwriting year, compare average claim size from the policy totals with the average from the claim detail. | yes | no | no |  |
| x-001 | For each underwriting year, show the premium we wrote next to how many claims are still open. | yes | no | no |  |
| x-032 | Show the LR alongside the case reserves by policy year. | yes | no | no |  |
| x-012 | For each underwriting year, how many claims per policy did we see and how much of the incurred has actually been paid? | yes | no | no |  |
| x-007 | How much premium did we write on policies that suffered a general average loss, and what loss ratio did those policie... | yes | no | no |  |
| x-006 | What is the loss ratio on the policies that still have an open claim? | yes | no | no |  |
| x-015 | For each client, give me the loss ratio and what portion of their incurred loss is still sitting in reserves. | yes | no | no |  |


## Scoring definition (quoted from `benchmark.py`)

> Scoring definition
> ------------------
> 
> Each fallback question (``run_benchmark``) is asked once, in its own Genie
> conversation (``ws.genie.start_conversation_and_wait``), at most
> ``max_workers`` at a time; HTTP 429 and 5xx responses are retried with
> exponential backoff (``_with_backoff``). Per result:
> 
> * **sql_generated**: the answer has a query attachment with non-empty SQL.
> * **sql_succeeded**: SQL was generated and its query result
>   (``ws.genie.get_message_attachment_query_result``) has statement state
>   ``SUCCEEDED``.
> * **matches_expected**: ``None`` when the question has no expectation, or has
>   only ``expected_sql`` and no ``warehouse_id`` was given (not evaluated).
>   Otherwise ``False`` unless the SQL succeeded and:
> 
>   * ``expected_answer`` is a scalar: some cell of the first result row equals
>     it;
>   * ``expected_answer`` is a list: the result rows equal the expected rows as a
>     multiset (row order ignored; a scalar list item is a one-column row);
>   * ``expected_sql`` (evaluated on ``warehouse_id``): the result rows equal the
>     expected query's rows as a multiset.
> 
>   When both are given, ``expected_answer`` is used. Values are compared after
>   normalization: numbers with relative tolerance 1e-4 (absolute 1e-6), other
>   values as trimmed, case-insensitive strings, ``NULL`` as ``None``.
> * **unit_mismatch**: the result is not a match, but would be if the expected
>   ratio were multiplied by 100 or divided by 100 (a 0-1 ratio returned as a
>   percentage, or the reverse). Ratio expectations are: a scalar of a
>   ``type:ratio`` question or any non-integral scalar; for row expectations, the
>   non-integral numeric cells. A unit mismatch still counts as a miss.
> * **needs_review** (evaluation runs only): Genie could not grade the answer;
>   it counts as not matched and is listed in ``EvalRun.needs_review``.
> 
> Summary counts: ``total``, ``sql_generated``, ``sql_succeeded``,
> ``with_expectations`` (results whose ``matches_expected`` is not ``None``),
> ``matches_expected``, ``errors``, ``unit_mismatch``, ``needs_review``.
> 
> **accuracy** = ``matches_expected / with_expectations`` when
> ``with_expectations > 0`` (``accuracy_basis = "expected"``), else
> ``sql_succeeded / total`` (``accuracy_basis = "succeeded"``); 0.0 for an empty
> run. The tuning gate is ``accuracy >= 0.70`` (``ACCURACY_GATE``). Per split,
> ``Summary.tuning`` and ``Summary.holdout`` are ``{n, correct, accuracy}`` over
> the results with expectations in that split (``accuracy`` 0.0 when ``n`` is 0).
> 
> L200-H also scores *correct interpretation*; that needs a person or a judge,
> so ``write_results_md`` leaves an empty ``Interpretation`` column for review.

## Evaluation notes

* Method: `benchmark.run_eval` (Genie benchmark evaluation run `01f1fa91d4e51add943fade8660a4bbc`), all 134 questions loaded as space benchmarks, both splits scored in one run. No fallback used.
* Space `01f1fa8cf5da18bc8adb48cb692ec77e`, deployed from `ontology-genie-agents` (dev) at 2026-12-18T03:18:57Z; evaluation started 2026-12-18T03:19:27.342078+00:00 (build run started 2026-12-18T02:15:54Z).
* `unit_mismatch`: 0, `needs_review`: 0. The evaluation run returns grades (GOOD/BAD) without result rows, so triage compares generated SQL with expected SQL.
