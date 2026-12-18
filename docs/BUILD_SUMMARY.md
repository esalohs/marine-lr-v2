# Build summary: marine_lr_v2 (marine_cargo_loss_ratio)

Written by session G3 (wave a2), build job `622301735375313` "[dev ethan_lee] marine_lr_v2: Build Waves", job runs `1046902695902108` and `115306281858737` (final), 2026-12-18. Branch `genie-build-marine_lr_v2`, bundle target `dev`.

**Development data.** All scores were measured on development (dummy) data. They are build checks, not client results.

## Versions

* Genie Ontology Modeled Knowledge SDK: `0.1.4` (wheel `/Volumes/crb_we_genie_build_waves_uat/dev_ethan_lee_ontology_sdk/sdk_wheels/releases/0.1.4/`; `__version__` 0.1.4 checked in this session)
* genie-build-waves: `v0.2.0` (`VERSION.txt` of the deployed instance `.bundle/genie-build-waves-marine-lr-v2/dev`)

## Build runs

| Job run | Waves |
| --- | --- |
| 515527076274713 | d0 (first attempt; integrate could not push) |
| 722153674521064 | d0 - d4 (Gate 1 review package) |
| 840386869272664 | d4 - d6 (Gate 1 recorded, pipeline authoring and converge) |
| 247035117893071 | d6 - d8 (pipeline converge rerun, reconciliation, Gate 2 package) |
| 594171174737290 | d8, 2 - 3 (Gate 2 recorded, metric view synthesis and registration) |
| 929557016731074 | 3 - 13 (registration, Pages, agent, benchmark, tuning) |
| 232485549581409 | 13, 14, a1, a2 (tuning, report simulation, Gate 3 package; G3 waited for review) |
| 1046902695902108 | a2 (Gate 3 recorded, this summary; gate stopped on the Gate 1 diagram check) |
| 115306281858737 | a2 (rerun after the owner revised the a2 gate for builds with no cross-system joins; ledger and diagram re-validated) |

## Deployed assets

Workspace: https://adb-7405610132179364.4.azuredatabricks.net

### Pipeline

* [[dev ethan_lee] marine_lr_v2_pipeline](https://adb-7405610132179364.4.azuredatabricks.net/pipelines/1d6167b7-ffa5-4a1b-bdd0-2af2da3553da) (id `1d6167b7-ffa5-4a1b-bdd0-2af2da3553da`, bundle `data-pipelines`, resource `de_pipeline`)

### Transform tables (`crb_we_marine_uat.dev_ethan_lee_transform_v2`, materialized views)

* [claim](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/claim), [claim_quarantine](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/claim_quarantine)
* [claim_financial](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/claim_financial), [claim_financial_quarantine](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/claim_financial_quarantine)
* [client](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/client), [client_quarantine](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/client_quarantine)
* [eclipse_claim_attributes](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/eclipse_claim_attributes), [eclipse_claim_attributes_quarantine](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/eclipse_claim_attributes_quarantine)
* [fx_rate](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/fx_rate), [fx_rate_quarantine](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/fx_rate_quarantine)
* [policy](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/policy), [policy_quarantine](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_transform_v2/policy_quarantine)

### Published tables (`crb_we_marine_uat.dev_ethan_lee_published_v2`, materialized views)

* [dim_client](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_published_v2/dim_client)
* [dim_policy](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_published_v2/dim_policy)
* [fact_claim_financial](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_published_v2/fact_claim_financial)
* [fact_policy_loss_ratio](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_published_v2/fact_policy_loss_ratio)

### Metric views (`crb_we_marine_uat.dev_ethan_lee_semantic_v2`)

* [mv_marine_cargo_loss_ratio_claim_financials](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_semantic_v2/mv_marine_cargo_loss_ratio_claim_financials)
* [mv_marine_cargo_loss_ratio_policy](https://adb-7405610132179364.4.azuredatabricks.net/explore/data/crb_we_marine_uat/dev_ethan_lee_semantic_v2/mv_marine_cargo_loss_ratio_policy) (materialization `loss_ratio_by_year_client`)
* Registration job `822426276895247`; results in [registration/registration_results.md](registration/registration_results.md)

### UC Pages (glossary)

22 pages in Discover domain `domains/024915a2-f501-4792-b1b9-9d85c91b18d0` ("development domain"), all **DRAFT** (Gate 3: publish after client data review). Page ids and terms: [pages/pages_results.md](pages/pages_results.md).

| Term | Page id |
| --- | --- |
| Accident Year | 23c11977-a52c-474d-872a-6e6ee82910e8 |
| Average Claim Severity | 39208250-1ed5-401d-8984-ab57da411957 |
| Claim Frequency | 91f92708-a3be-47e1-ad81-6f9fcf540df4 |
| Claim Status | fec81759-5362-44b0-a682-54261b7a0ff8 |
| Conveyance | e92d494c-eabc-4f1b-9fcc-c734794fb216 |
| Deposit Premium | abe76003-7405-42e5-8b63-a277253af21b |
| Earned Premium | 7302151d-0eb8-4a11-8d3c-254b8171b14e |
| General Average | 0dae42e2-8382-4f64-b353-8f4403d43488 |
| Incurred Loss | 5b79a9ad-a363-4ed1-baa5-9ca35580ce05 |
| Loss Ratio | 5d3bd872-aed6-4a63-bca3-7333c0ee6dab |
| Net Loss Ratio | bb1b382d-5b04-455b-aaf3-3ec7028c2e79 |
| Open Cover | 2835d19d-c017-4a6b-92b5-e2cb10bdacfc |
| Outstanding Claim Reserve | de2df5b4-883c-4e5f-a405-ab5c0ee88460 |
| Paid Loss | 2377a2f9-e181-4ac4-9bf5-0349dbb10ad5 |
| Paid Loss Ratio | 7fbed7a3-b283-46d6-ae70-a0fd6440e38b |
| Paid-to-Incurred Ratio | 933bbac8-b730-4d9c-832a-1fbecc4c5fb8 |
| Particular Average | 8c03bbfd-9af1-4575-bb26-cfc29e7604ae |
| Recoveries | 6b8d092f-eb7a-4a48-8ac7-a64c325402aa |
| Reporting Currency Conversion | 2ddb0b47-dd7b-48ea-a530-7eacc1299d03 |
| Subscription Line | 6eeebde6-035b-4925-9a63-52555f469ab7 |
| Underwriting Year | 43bfdd1c-df0a-4892-8361-cd38308a2f35 |
| Written Premium | 35320814-8098-4a52-be9c-bd68cdfe20cd |

### Genie Agent

* [[dev ethan_lee] Marine Cargo Loss Ratio Agent](https://adb-7405610132179364.4.azuredatabricks.net/genie/rooms/01f1fa8cf5da18bc8adb48cb692ec77e) (space `01f1fa8cf5da18bc8adb48cb692ec77e`, bundle `marine_lr_v2-ontology-genie-agents`, target dev); deploy and probe: [deployment/deployment_results.md](deployment/deployment_results.md)

## Results (development data)

* Benchmark: 134 questions (105 tuning, 29 holdout). Baseline 78/105 tuning, 23/29 holdout; iteration 6 (accepted) 92/105 = 87.6% tuning, 24/29 = 82.8% holdout (eval run `01f1fab7b30419c891eb798cfcad7c99`). Details: [tuning/tuning_summary.md](tuning/tuning_summary.md).
* Report simulation: 32/33 turns = 97.0% (target 80%); failed turn r2-t06. Details: [evaluation/report_simulation_results.md](evaluation/report_simulation_results.md).

## Review rounds

Ledger of answers: [../reviews/decisions.yaml](../reviews/decisions.yaml) (30 decisions: 14 Gate 1, 16 Gate 3).

| Gate | Round | Outcome | Answered | Decisions recorded |
| --- | --- | --- | --- | --- |
| Gate 1 design | [round 1](../reviews/gate1-design/round-1/README.md) ([questions.yaml](../reviews/gate1-design/round-1/questions.yaml)) | approved | ethan.lee@databricks.com, 2026-12-16 | 14 |
| Gate 2 data | [round 1](../reviews/gate2-data/round-1/README.md) ([questions.yaml](../reviews/gate2-data/round-1/questions.yaml)) | approved, no questions | ethan.lee@databricks.com, 2026-12-17 | 0 |
| Gate 3 acceptance | [round 1](../reviews/gate3-acceptance/round-1/README.md) ([questions.yaml](../reviews/gate3-acceptance/round-1/questions.yaml)) | approved | ethan.lee@databricks.com, 2026-12-18 | 16 |

Gate 3 sign-off comment: "Accepted on development data. Benchmark fixes (x-003, x-006/007/009/027/036/041, a-022, b-032) and r2-t06 go to the next build with a new baseline."

### Backlog for the next build (from Gate 3)

* Benchmark fixes (new baseline): x-003 (counts 0, other values NULL), x-006, x-007, x-009, x-027, x-036, x-041 (extra unrequested columns are not a miss), a-022 and b-032 (either view answers outstanding reserve by UW year), a-043 (per-currency totals).
* b-014: accepted as is.
* r2-t06: fix (broker-office claims; `mv_marine_cargo_loss_ratio_claim_financials`).
* Publish the 22 UC Pages after client data review.

## Entity-relationship diagram

Generated from joins.json. Interactive version with measures and SQL: [erd.html](erd/erd.html).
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

Note: `docs/joins/joins.json` has no cross_system joins (the 11 joins in `docs/data_profiles/joins.json` are all within one source system). Gate 1 round 1 (2026-12-16) therefore had no `cross_system_joins` question, so the diagram marks no join as confirmed or rejected and `erd.html` reads "Not reviewed at Gate 1 yet". The failed join ECLIPSE_LOSS to CLIENT_PARTY was accepted at Gate 1 as decision `failed_join_eclipse_loss_to_client_party` (a `finding`, which the diagram does not read).
