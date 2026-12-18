-- Ground truth for report r1_underwriting_year_review (session 18, wave 14, build run 232485549581409)
-- Persona: Head of Marine Cargo Underwriting preparing the quarterly underwriting-year portfolio review
-- Each turn query is the final SELECT; prepend docs/evaluation/ground_truth/_base.sql (the shared CTE over the source tables).
-- Run read-only on warehouse 5515d771ccfdc65c at 2026-12-18T13:25:41Z (before the Genie conversation for this report was started).

-- turn: r1-t01
-- question: What is our total written premium and total gross incurred loss in USD across all underwriting years?
-- statement_id: 01f1fae6-4954-1845-bf27-bc37588b734c  state: SUCCEEDED
-- expected: {"cols": ["written_premium_usd", "gross_incurred_usd"], "rows": [["136000000.0000", "25233969.99"]]}
SELECT (SELECT sum(premium_usd) FROM pol) AS written_premium_usd, round(sum(incurred_usd),2) AS gross_incurred_usd FROM cf;

-- turn: r1-t02
-- question: Show the gross incurred loss ratio on written premium by underwriting year.
-- statement_id: 01f1fae6-5106-13e6-a9aa-903668bf8480  state: SUCCEEDED
-- expected: {"cols": ["underwriting_year", "gross_loss_ratio"], "rows": [["2021", "0.4634"], ["2022", "0.0350"], ["2023", "0.0470"], ["2024", "0.0653"], ["2025", "0.0378"], ["2026", "0.0000"]]}
SELECT p.underwriting_year, round(coalesce(c.inc,0)/p.prem,4) AS gross_loss_ratio FROM (SELECT underwriting_year, sum(premium_usd) prem FROM pol GROUP BY 1) p LEFT JOIN (SELECT underwriting_year, sum(incurred_usd) inc FROM cf GROUP BY 1) c USING (underwriting_year) ORDER BY 1;

-- turn: r1-t03
-- question: Which underwriting year has the highest loss ratio, and what is it?
-- statement_id: 01f1fae6-52f6-1789-a6df-21243ea867e7  state: SUCCEEDED
-- expected: {"cols": ["underwriting_year", "gross_loss_ratio"], "rows": [["2021", "0.4634"]]}
SELECT p.underwriting_year, round(c.inc/p.prem,4) AS gross_loss_ratio FROM (SELECT underwriting_year, sum(premium_usd) prem FROM pol GROUP BY 1) p JOIN (SELECT underwriting_year, sum(incurred_usd) inc FROM cf GROUP BY 1) c USING (underwriting_year) ORDER BY 2 DESC LIMIT 1;

-- turn: r1-t04
-- question: What is the overall loss ratio net of recoveries for the whole portfolio?
-- statement_id: 01f1fae6-5470-1846-81b1-4476b0ec9bd0  state: SUCCEEDED
-- expected: {"cols": ["net_loss_ratio"], "rows": [["0.1855"]]}
SELECT round(sum(incurred_net_usd)/(SELECT sum(premium_usd) FROM pol),4) AS net_loss_ratio FROM cf;

-- turn: r1-t05
-- question: How many policies were written in each underwriting year?
-- statement_id: 01f1fae6-55cb-1c6d-becb-ddedfb87e8e4  state: SUCCEEDED
-- expected: {"cols": ["underwriting_year", "policies"], "rows": [["2021", "42"], ["2022", "43"], ["2023", "44"], ["2024", "44"], ["2025", "44"], ["2026", "2"]]}
SELECT underwriting_year, count(*) AS policies FROM pol GROUP BY 1 ORDER BY 1;

-- turn: r1-t06
-- question: How many policies have had no claims at all, and how much premium do they carry?
-- statement_id: 01f1fae6-56a7-1520-9d8d-405ef0b3bbf6  state: SUCCEEDED
-- expected: {"cols": ["nil_claim_policies", "premium_usd"], "rows": [["10", "5000000.0000"]]}
SELECT count(*) AS nil_claim_policies, sum(premium_usd) AS premium_usd FROM pol WHERE policy_id NOT IN (SELECT policy_id FROM cf);

-- turn: r1-t07
-- question: What is the paid loss ratio for the whole portfolio?
-- statement_id: 01f1fae6-57f5-1ced-9ff3-e8fc3eaca909  state: SUCCEEDED
-- expected: {"cols": ["paid_loss_ratio"], "rows": [["0.1850"]]}
SELECT round(sum(paid_usd)/(SELECT sum(premium_usd) FROM pol),4) AS paid_loss_ratio FROM cf;

-- turn: r1-t08
-- question: How many claims are there in each underwriting year?
-- statement_id: 01f1fae6-594f-19ae-8e15-07fdb17263fd  state: SUCCEEDED
-- expected: {"cols": ["underwriting_year", "claims"], "rows": [["2021", "43"], ["2022", "43"], ["2023", "45"], ["2024", "46"], ["2025", "46"]]}
SELECT underwriting_year, count(DISTINCT claim_id) AS claims FROM cf GROUP BY 1 ORDER BY 1;

-- turn: r1-t09
-- question: What is the total outstanding claim reserve in USD?
-- statement_id: 01f1fae6-5a42-1ac5-99bf-2153e8b3117a  state: SUCCEEDED
-- expected: {"cols": ["outstanding_usd"], "rows": [["75400.00"]]}
SELECT round(sum(outstanding_usd),2) AS outstanding_usd FROM cf;
