# Report Personas — marine_cargo_loss_ratio (session 18, wave 14)

Written 2026-12-18 by session 18 (build run 232485549581409) before any Genie conversation was started. Inputs: `docs/research/`, `docs/semantics/`, `docs/data_profiles/`, `docs/inputs_report.md`, `docs/design/pipeline_design.md`, `reviews/decisions.yaml`, `docs/deployment/deployment_results.md` (space id). No file under `docs/tuning/` and no agent instructions were read.

Each report is asked as one Genie conversation on space `01f1fa8cf5da18bc8adb48cb692ec77e` (`[dev ethan_lee] Marine Cargo Loss Ratio Agent`). Ground truth per turn: `ground_truth/<report>.sql` (final SELECT, prepend `ground_truth/_base.sql`).

## r1 — Underwriting-year portfolio review (9 turns)

Persona: Head of Marine Cargo Underwriting preparing the quarterly underwriting-year portfolio review.

1. What is our total written premium and total gross incurred loss in USD across all underwriting years?
2. Show the gross incurred loss ratio on written premium by underwriting year.
3. Which underwriting year has the highest loss ratio, and what is it?
4. What is the overall loss ratio net of recoveries for the whole portfolio?
5. How many policies were written in each underwriting year?
6. How many policies have had no claims at all, and how much premium do they carry?
7. What is the paid loss ratio for the whole portfolio?
8. How many claims are there in each underwriting year?
9. What is the total outstanding claim reserve in USD?

## r2 — Client renewal review (8 turns)

Persona: Client relationship lead reviewing loss experience by client ahead of renewals.

1. Which 5 clients have the highest gross incurred losses in USD?
2. What is the gross loss ratio on written premium for each of those 5 clients?
3. How many distinct clients have at least one claim?
4. How many claims does the client with the highest incurred losses have?
5. For underwriting year 2021, which 3 clients had the highest gross incurred in USD?
6. Are any claims booked to broker offices rather than real clients?
7. Which clients still have outstanding claim reserves, and how much in USD?
8. How much written premium sits on policies that have no client assigned because they never had a claim?

## r3 — Currency and claims finance reconciliation (8 turns)

Persona: Claims finance analyst reconciling claim amounts in original currency and USD.

1. Show gross incurred losses in original currency, broken down by claim currency.
2. Now show the same incurred amounts converted to USD by currency.
3. Split paid and outstanding in original currency by currency.
4. How many claims are in each claim currency?
5. How many claims are still open, and what is their outstanding amount in USD?
6. What is the average gross incurred per claim in USD?
7. What share of gross incurred has been paid so far (paid to incurred ratio)?
8. What are total recoveries in USD?

## r4 — Conveyance and general average (8 turns)

Persona: Marine cargo portfolio analyst looking at conveyance exposure and general average claims.

1. Show gross incurred losses in USD by conveyance.
2. How many claims are there on each conveyance?
3. How many general average claims do we have, and what is their gross incurred in USD?
4. What is total gross incurred in USD excluding general average claims?
5. Which underwriting year is the general average claim in, and is it open or closed?
6. What is the loss ratio excluding general average for underwriting year 2023?
7. How much has been paid in USD on each conveyance?
8. How many open claims are there on each conveyance?

## Grading rule (pre-registered)

For each turn, the expected values are the ground-truth result cells. A turn is `pass` when Genie returns a query result (or, for a yes/no or count of zero, a text answer) containing every expected value: numbers within 0.5% relative or 0.01 absolute (ratios accepted as fraction or percent), labels matched case-insensitively. `partial` (0.5) when at least half of the expected numeric values are matched, `fail` (0) otherwise or when Genie returns no answer. Report score = mean turn score; overall score = mean over all 33 turns. Target 80% (recorded, not gated).
