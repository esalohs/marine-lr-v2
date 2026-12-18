-- Ground truth for report r4_conveyance_general_average (session 18, wave 14, build run 232485549581409)
-- Persona: Marine cargo portfolio analyst looking at conveyance exposure and general average claims
-- Each turn query is the final SELECT; prepend docs/evaluation/ground_truth/_base.sql (the shared CTE over the source tables).
-- Run read-only on warehouse 5515d771ccfdc65c at 2026-12-18T13:25:41Z (before the Genie conversation for this report was started).

-- turn: r4-t01
-- question: Show gross incurred losses in USD by conveyance.
-- statement_id: 01f1fae6-69b6-122b-b04e-f6db977820d1  state: SUCCEEDED
-- expected: {"cols": ["conveyance", "incurred_usd"], "rows": [["Canada to Finland", "22597080.90"], ["Fictional Harbour Terminal", "2636889.09"]]}
SELECT conveyance, round(sum(incurred_usd),2) AS incurred_usd FROM cf GROUP BY 1 ORDER BY 2 DESC;

-- turn: r4-t02
-- question: How many claims are there on each conveyance?
-- statement_id: 01f1fae6-6ac5-1816-a160-48a1dd2adbf7  state: SUCCEEDED
-- expected: {"cols": ["conveyance", "claims"], "rows": [["Fictional Harbour Terminal", "112"], ["Canada to Finland", "111"]]}
SELECT conveyance, count(DISTINCT claim_id) AS claims FROM cf GROUP BY 1 ORDER BY 2 DESC;

-- turn: r4-t03
-- question: How many general average claims do we have, and what is their gross incurred in USD?
-- statement_id: 01f1fae6-6bba-1441-b5e4-303169d55d16  state: SUCCEEDED
-- expected: {"cols": ["ga_claims", "ga_incurred_usd"], "rows": [["1", "92000.00"]]}
SELECT count(DISTINCT claim_id) AS ga_claims, round(sum(incurred_usd),2) AS ga_incurred_usd FROM cf WHERE is_general_average;

-- turn: r4-t04
-- question: What is total gross incurred in USD excluding general average claims?
-- statement_id: 01f1fae6-6cae-119a-b0e9-3d870361a7d9  state: SUCCEEDED
-- expected: {"cols": ["incurred_excl_ga_usd"], "rows": [["25141969.99"]]}
SELECT round(sum(incurred_usd),2) AS incurred_excl_ga_usd FROM cf WHERE NOT is_general_average;

-- turn: r4-t05
-- question: Which underwriting year is the general average claim in, and is it open or closed?
-- statement_id: 01f1fae6-6d95-1494-aeda-07d66ae3789c  state: SUCCEEDED
-- expected: {"cols": ["underwriting_year", "claim_status_code"], "rows": [["2023", "Closed"]]}
SELECT DISTINCT underwriting_year, claim_status_code FROM cf WHERE is_general_average;

-- turn: r4-t06
-- question: What is the loss ratio excluding general average for underwriting year 2023?
-- statement_id: 01f1fae6-6e66-1052-9c58-8e4e1e181301  state: SUCCEEDED
-- expected: {"cols": ["loss_ratio_excl_ga"], "rows": [["0.0429"]]}
SELECT round(sum(cf.incurred_usd)/(SELECT sum(premium_usd) FROM pol WHERE underwriting_year = 2023),4) AS loss_ratio_excl_ga FROM cf WHERE underwriting_year = 2023 AND NOT is_general_average;

-- turn: r4-t07
-- question: How much has been paid in USD on each conveyance?
-- statement_id: 01f1fae6-6f97-183c-a0eb-389c9b15853e  state: SUCCEEDED
-- expected: {"cols": ["conveyance", "paid_usd"], "rows": [["Canada to Finland", "22547080.90"], ["Fictional Harbour Terminal", "2611489.09"]]}
SELECT conveyance, round(sum(paid_usd),2) AS paid_usd FROM cf GROUP BY 1 ORDER BY 2 DESC;

-- turn: r4-t08
-- question: How many open claims are there on each conveyance?
-- statement_id: 01f1fae6-70ac-15fd-9bff-998be5a0edc6  state: SUCCEEDED
-- expected: {"cols": ["conveyance", "open_claims"], "rows": [["Canada to Finland", "1"], ["Fictional Harbour Terminal", "1"]]}
SELECT conveyance, count(DISTINCT claim_id) AS open_claims FROM cf WHERE claim_status_code = 'Open' GROUP BY 1 ORDER BY 1;
