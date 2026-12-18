-- Shared CTE for the session 18 report-simulation ground truth (wave 14, build run 232485549581409).
-- Over the SOURCE tables only (not the metric views, not the published tables).
-- Rules follow reviews/decisions.yaml (Gate 1): current valuation financial detail summed to (claim, currency);
-- USD = native x ECLIPSE rate_to_usd of the latest effective_date <= valued_as_of; underwriting year = year(pas_policy.inception);
-- written premium = pas_policy.gross_premium (USD on every policy); net = incurred - recovered_total;
-- general average = 'general average' in loss_claims.description or any Eclipse ClaimDescription;
-- conveyance = most frequent Eclipse LocationName per loss_claims.risk_location_id; client = loss_claims.client_party_id -> client_party.party_id.
-- Usage: <this file> followed by a turn's final SELECT from docs/evaluation/ground_truth/<report>.sql.
WITH fd AS (
  SELECT claim_id, currency_code, max(valued_as_of) AS valued_as_of,
         sum(incurred_total) AS incurred, sum(paid_total) AS paid,
         sum(outstanding_total) AS outstanding, sum(recovered_total) AS recovered
  FROM crb_we_di_uat.published.loss_claims_financial_detail
  WHERE is_current
  GROUP BY claim_id, currency_code),
fx AS (
  SELECT fd.claim_id, fd.currency_code, max_by(r.rate_to_usd, r.effective_date) AS rate_to_usd
  FROM fd JOIN crb_we_di_uat.raw.fx_rates r
    ON r.currency_code = fd.currency_code AND r.rate_type = 'ECLIPSE' AND r.effective_date <= fd.valued_as_of
  GROUP BY fd.claim_id, fd.currency_code),
pol AS (
  SELECT p.policy_id, cp.claim_policy_id, year(p.inception) AS underwriting_year, p.gross_premium AS premium_usd
  FROM crb_we_di_uat.raw.pas_policy p
  JOIN crb_we_di_uat.published.claim_policy cp ON cp.pas_policy_id = p.policy_id),
ecl AS (
  SELECT BrokerClaimNumber AS broker_claim_number,
         max(lower(coalesce(ClaimDescription, '')) RLIKE 'general average') AS ga_text
  FROM crb_we_di_uat.raw.eclipse_loss GROUP BY BrokerClaimNumber),
loc AS (
  SELECT risk_location_id, max_by(LocationName, n) AS conveyance FROM (
    SELECT lc.risk_location_id, e.LocationName, count(*) AS n
    FROM crb_we_di_uat.published.loss_claims lc
    JOIN crb_we_di_uat.raw.eclipse_loss e ON e.BrokerClaimNumber = lc.broker_claim_number
    GROUP BY lc.risk_location_id, e.LocationName) GROUP BY risk_location_id),
clm AS (
  SELECT lc.claim_id, lc.claim_policy_id, lc.client_party_id, lc.claim_status_code, loc.conveyance,
         (lower(coalesce(lc.description, '')) RLIKE 'general average' OR coalesce(ecl.ga_text, false)) AS is_general_average
  FROM crb_we_di_uat.published.loss_claims lc
  LEFT JOIN ecl ON ecl.broker_claim_number = lc.broker_claim_number
  LEFT JOIN loc ON loc.risk_location_id = lc.risk_location_id),
cf AS (
  SELECT fd.claim_id, fd.currency_code, clm.client_party_id, clm.claim_status_code, clm.conveyance, clm.is_general_average,
         pol.policy_id, pol.underwriting_year,
         fd.incurred, fd.paid, fd.outstanding, fd.recovered, fd.incurred - fd.recovered AS incurred_net,
         fd.incurred * fx.rate_to_usd AS incurred_usd, fd.paid * fx.rate_to_usd AS paid_usd,
         fd.outstanding * fx.rate_to_usd AS outstanding_usd, (fd.incurred - fd.recovered) * fx.rate_to_usd AS incurred_net_usd
  FROM fd JOIN fx ON fx.claim_id = fd.claim_id AND fx.currency_code = fd.currency_code
  JOIN clm ON clm.claim_id = fd.claim_id
  JOIN pol ON pol.claim_policy_id = clm.claim_policy_id)
-- Sanity (run 2026-12-18): cf = 224 rows / 223 claims; incurred_usd 25,233,969.99; paid_usd 25,158,569.99; pol = 219 policies, premium 136,000,000.
