-- Ground truth for report r2_client_review (session 18, wave 14, build run 232485549581409)
-- Persona: Client relationship lead reviewing loss experience by client ahead of renewals
-- Each turn query is the final SELECT; prepend docs/evaluation/ground_truth/_base.sql (the shared CTE over the source tables).
-- Run read-only on warehouse 5515d771ccfdc65c at 2026-12-18T13:25:41Z (before the Genie conversation for this report was started).

-- turn: r2-t01
-- question: Which 5 clients have the highest gross incurred losses in USD?
-- statement_id: 01f1fae6-5b38-1d01-b322-245f51e0076e  state: SUCCEEDED
-- expected: {"cols": ["party_name", "incurred_usd"], "rows": [["Prairie Grain Co", "21356975.55"], ["Various", "482011.70"], ["Fictional Cargo Trader 014 Ltd", "251188.39"], ["Fictional Cargo Trader 002 Ltd", "176186.61"], ["Fictional Cargo Trader 016 Ltd", "148494.66"]]}
SELECT c.party_name, round(sum(cf.incurred_usd),2) AS incurred_usd FROM cf JOIN crb_we_di_uat.raw.client_party c ON c.party_id = cf.client_party_id GROUP BY 1 ORDER BY 2 DESC LIMIT 5;

-- turn: r2-t02
-- question: What is the gross loss ratio on written premium for each of those 5 clients?
-- statement_id: 01f1fae6-7a50-155c-b6c4-8074ba1b8298  state: SUCCEEDED
-- expected: {"cols": ["party_name", "gross_loss_ratio"], "rows": [["Prairie Grain Co", "0.7364"], ["Various", "0.3213"], ["Fictional Cargo Trader 014 Ltd", "0.1005"], ["Fictional Cargo Trader 002 Ltd", "0.0705"], ["Fictional Cargo Trader 016 Ltd", "0.0594"]]}
SELECT c.party_name, round(inc.inc/prem.prem,4) AS gross_loss_ratio FROM (SELECT client_party_id, sum(incurred_usd) inc FROM cf GROUP BY 1) inc JOIN (SELECT pc.client_party_id, sum(pol.premium_usd) prem FROM (SELECT DISTINCT policy_id, client_party_id FROM cf) pc JOIN pol ON pol.policy_id = pc.policy_id GROUP BY 1) prem ON prem.client_party_id = inc.client_party_id JOIN crb_we_di_uat.raw.client_party c ON c.party_id = inc.client_party_id ORDER BY inc.inc DESC LIMIT 5;

-- turn: r2-t03
-- question: How many distinct clients have at least one claim?
-- statement_id: 01f1fae6-5cb0-14e6-8acd-f7c1b6a0d0ae  state: SUCCEEDED
-- expected: {"cols": ["clients_with_claims"], "rows": [["43"]]}
SELECT count(DISTINCT client_party_id) AS clients_with_claims FROM cf;

-- turn: r2-t04
-- question: How many claims does the client with the highest incurred losses have?
-- statement_id: 01f1fae6-5db3-19b2-9da0-ad4bf9c4ebcf  state: SUCCEEDED
-- expected: {"cols": ["party_name", "claims"], "rows": [["Prairie Grain Co", "16"]]}
SELECT c.party_name, count(DISTINCT cf.claim_id) AS claims FROM cf JOIN crb_we_di_uat.raw.client_party c ON c.party_id = cf.client_party_id GROUP BY 1 ORDER BY sum(cf.incurred_usd) DESC LIMIT 1;

-- turn: r2-t05
-- question: For underwriting year 2021, which 3 clients had the highest gross incurred in USD?
-- statement_id: 01f1fae6-5eec-174b-a933-fa7f78b76380  state: SUCCEEDED
-- expected: {"cols": ["party_name", "incurred_usd"], "rows": [["Prairie Grain Co", "20431374.50"], ["Fictional Cargo Trader 038 Ltd", "84639.15"], ["Fictional Cargo Trader 016 Ltd", "66202.24"]]}
SELECT c.party_name, round(sum(cf.incurred_usd),2) AS incurred_usd FROM cf JOIN crb_we_di_uat.raw.client_party c ON c.party_id = cf.client_party_id WHERE cf.underwriting_year = 2021 GROUP BY 1 ORDER BY 2 DESC LIMIT 3;

-- turn: r2-t06
-- question: Are any claims booked to broker offices rather than real clients?
-- statement_id: 01f1fae6-600a-1fb3-a4b1-8ecdd896d49e  state: SUCCEEDED
-- expected: {"cols": ["broker_office_claims"], "rows": [["0"]]}
SELECT count(DISTINCT cf.claim_id) AS broker_office_claims FROM cf JOIN crb_we_di_uat.raw.client_party c ON c.party_id = cf.client_party_id WHERE c.is_broker_office;

-- turn: r2-t07
-- question: Which clients still have outstanding claim reserves, and how much in USD?
-- statement_id: 01f1fae6-6100-111d-b344-02931946543b  state: SUCCEEDED
-- expected: {"cols": ["party_name", "outstanding_usd"], "rows": [["Prairie Grain Co", "50000.00"], ["Various", "25400.00"]]}
SELECT c.party_name, round(sum(cf.outstanding_usd),2) AS outstanding_usd FROM cf JOIN crb_we_di_uat.raw.client_party c ON c.party_id = cf.client_party_id GROUP BY 1 HAVING sum(cf.outstanding_usd) > 0 ORDER BY 2 DESC;

-- turn: r2-t08
-- question: How much written premium sits on policies that have no client assigned because they never had a claim?
-- statement_id: 01f1fae6-61fa-127e-a6b6-5ae529fa269a  state: SUCCEEDED
-- expected: {"cols": ["unassigned_premium_usd"], "rows": [["5000000.0000"]]}
SELECT sum(premium_usd) AS unassigned_premium_usd FROM pol WHERE policy_id NOT IN (SELECT policy_id FROM cf);
