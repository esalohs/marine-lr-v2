## Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd.html).
```mermaid
erDiagram
  CLAIM_POLICY {
    key claim_policy_id PK
  }
  LOSS_CLAIMS {
    key claim_id PK
  }
  LOSS_CLAIMS_FINANCIAL_DETAIL {
    key loss_claims_financial_detail_id PK
  }
  PAS_POLICY {
    key policy_id PK
  }
  CLIENT_PARTY {
    key party_id PK
  }
  FX_RATES {
    key currency_code PK
    key rate_type PK
    key effective_date PK
  }
  ECLIPSE_LOSS {
    key LossId PK
  }
  LOSS_CLAIMS }o--|| CLAIM_POLICY : "claim_policy_id = claim_policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "pas_policy_id = policy_id"
  CLAIM_POLICY ||--|| PAS_POLICY : "policy_number = policy_number"
  LOSS_CLAIMS }o--|| CLIENT_PARTY : "client_party_id = party_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| LOSS_CLAIMS : "claim_id = claim_id"
  ECLIPSE_LOSS }o--|| LOSS_CLAIMS : "BrokerClaimNumber = broker_claim_number (1.8% orphans)"
  ECLIPSE_LOSS }o--|| PAS_POLICY : "PASPolicyId = policy_id"
  ECLIPSE_LOSS }o--|| PAS_POLICY : "PolicyNumber = policy_number"
  ECLIPSE_LOSS }o..o{ CLIENT_PARTY : "FAILED: GlobalClientId = global_party_id"
  LOSS_CLAIMS_FINANCIAL_DETAIL }o--|| FX_RATES : "currency_code = currency_code"
  ECLIPSE_LOSS }o--|| FX_RATES : "CurrencyCode = currency_code"
  %% lineage (derived): ECLIPSE_LOSS -> LOSS_CLAIMS
  %% lineage (derived): ECLIPSE_LOSS -> LOSS_CLAIMS_FINANCIAL_DETAIL
  %% lineage (derived): PAS_POLICY -> CLAIM_POLICY
```
