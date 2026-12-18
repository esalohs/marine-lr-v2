-- Ground truth for report r3_currency_claims (session 18, wave 14, build run 232485549581409)
-- Persona: Claims finance analyst reconciling claim amounts in original currency and USD
-- Each turn query is the final SELECT; prepend docs/evaluation/ground_truth/_base.sql (the shared CTE over the source tables).
-- Run read-only on warehouse 5515d771ccfdc65c at 2026-12-18T13:25:41Z (before the Genie conversation for this report was started).

-- turn: r3-t01
-- question: Show gross incurred losses in original currency, broken down by claim currency.
-- statement_id: 01f1fae6-62ec-1d76-a577-782e39fee52b  state: SUCCEEDED
-- expected: {"cols": ["currency_code", "incurred_original_ccy"], "rows": [["EUR", "1225526.00"], ["GBP", "1683995.00"], ["USD", "21759473.00"]]}
SELECT currency_code, round(sum(incurred),2) AS incurred_original_ccy FROM cf GROUP BY 1 ORDER BY 1;

-- turn: r3-t02
-- question: Now show the same incurred amounts converted to USD by currency.
-- statement_id: 01f1fae6-63c1-1ce8-851f-48bb98369e5d  state: SUCCEEDED
-- expected: {"cols": ["currency_code", "incurred_usd"], "rows": [["EUR", "1335823.34"], ["GBP", "2138673.65"], ["USD", "21759473.00"]]}
SELECT currency_code, round(sum(incurred_usd),2) AS incurred_usd FROM cf GROUP BY 1 ORDER BY 1;

-- turn: r3-t03
-- question: Split paid and outstanding in original currency by currency.
-- statement_id: 01f1fae6-648d-1f67-96d3-f1a15324d082  state: SUCCEEDED
-- expected: {"cols": ["currency_code", "paid_original_ccy", "outstanding_original_ccy"], "rows": [["EUR", "1225526.00", "0.00"], ["GBP", "1663995.00", "20000.00"], ["USD", "21709473.00", "50000.00"]]}
SELECT currency_code, round(sum(paid),2) AS paid_original_ccy, round(sum(outstanding),2) AS outstanding_original_ccy FROM cf GROUP BY 1 ORDER BY 1;

-- turn: r3-t04
-- question: How many claims are in each claim currency?
-- statement_id: 01f1fae6-6563-1ca8-9237-333fb0c02379  state: SUCCEEDED
-- expected: {"cols": ["currency_code", "claims"], "rows": [["EUR", "63"], ["GBP", "77"], ["USD", "84"]]}
SELECT currency_code, count(DISTINCT claim_id) AS claims FROM cf GROUP BY 1 ORDER BY 1;

-- turn: r3-t05
-- question: How many claims are still open, and what is their outstanding amount in USD?
-- statement_id: 01f1fae6-663a-1911-8bca-63a1d660c972  state: SUCCEEDED
-- expected: {"cols": ["open_claims", "outstanding_usd"], "rows": [["2", "75400.00"]]}
SELECT count(DISTINCT claim_id) AS open_claims, round(sum(outstanding_usd),2) AS outstanding_usd FROM cf WHERE claim_status_code = 'Open';

-- turn: r3-t06
-- question: What is the average gross incurred per claim in USD?
-- statement_id: 01f1fae6-6738-1a23-9093-c2eca4a09dc0  state: SUCCEEDED
-- expected: {"cols": ["avg_incurred_per_claim_usd"], "rows": [["113156.82"]]}
SELECT round(sum(incurred_usd)/count(DISTINCT claim_id),2) AS avg_incurred_per_claim_usd FROM cf;

-- turn: r3-t07
-- question: What share of gross incurred has been paid so far (paid to incurred ratio)?
-- statement_id: 01f1fae6-6814-1099-b9c2-dc95f1d89ad5  state: SUCCEEDED
-- expected: {"cols": ["paid_to_incurred"], "rows": [["0.9970"]]}
SELECT round(sum(paid_usd)/sum(incurred_usd),4) AS paid_to_incurred FROM cf;

-- turn: r3-t08
-- question: What are total recoveries in USD?
-- statement_id: 01f1fae6-7b8e-1322-a61d-b9a7fd88c68b  state: SUCCEEDED
-- expected: {"cols": ["recoveries_usd"], "rows": [["0.00"]]}
SELECT round(sum(incurred_usd - incurred_net_usd),2) AS recoveries_usd FROM cf;
