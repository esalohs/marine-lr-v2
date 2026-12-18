# UC Pages dry run (wave 4, session 07)

Build run 929557016731074. SDK `genie_ontology_modeled_knowledge_sdk` 0.1.4 (wheel), `pages.upsert_pages(terms, RestPagesClient(ws), domain_id=<sdk_config.json pages_domain_id>, dry_run=True, status=DRAFT)`.

Inputs: 22 terms parsed from `docs/semantics/`. `docs/context/glossary_candidates/` does not exist, so no merge was needed.

Result: 22 planned creates, 0 updates, 0 errors. Nothing was written.

`collisions` are same-title pages in other Discover domains. The SDK matches titles only within the target domain and never changes pages in another domain, so these are informational only.

| Term | Planned action | Same-title pages in other domains |
| --- | --- | --- |
| Accident Year | created | c6c41614-c553-4b0b-851e-c0501c49e981 |
| Average Claim Severity | created | - |
| Claim Frequency | created | 72f0b383-b4d7-4719-9049-3f303c8bb9b7 |
| Claim Status | created | 558a1301-0b75-4043-8629-6ec8a424d437 |
| Conveyance | created | - |
| Deposit Premium | created | 7b5632dd-d742-4441-a5d1-8600de46961e |
| Earned Premium | created | 4fc9f7c1-2b84-48f5-a493-eac360d42973, e39312d3-b7c7-46eb-83d1-2eb2aab354fb |
| General Average | created | 66f4cf38-2000-46a6-a4a4-1e9634f61d99 |
| Incurred Loss | created | d441916b-c231-4af5-ac16-1faaf0e18996 |
| Loss Ratio | created | a544ee4f-cf50-41e5-9c48-49bf29afe17e, f92ee3ff-e7f2-436f-b0f4-6cb3df46dfb7 |
| Net Loss Ratio | created | 17fd70b2-363f-47d3-b579-bbdd5744933b |
| Open Cover | created | 1fc9353d-eaa6-4961-b10b-121305edd953 |
| Outstanding Claim Reserve | created | - |
| Paid Loss | created | b50cef46-05d4-4496-b4c8-aaee989fa9bf |
| Paid Loss Ratio | created | d13f124e-a898-4cf1-b1fb-51132ea956ff |
| Paid-to-Incurred Ratio | created | - |
| Particular Average | created | 57b85433-d329-417b-9220-aae3fea2fd81 |
| Recoveries | created | - |
| Reporting Currency Conversion | created | 3d71394f-9910-4a3f-b817-667a2d066c99 |
| Subscription Line | created | - |
| Underwriting Year | created | 6fe4ab87-830a-48b5-b090-756454608159 |
| Written Premium | created | - |
