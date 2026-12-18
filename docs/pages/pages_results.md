# UC Pages results (wave 4, session 07)

Build run 929557016731074. Live upsert with SDK 0.1.4 `pages.upsert_pages(..., dry_run=False, status=DRAFT)` into the Discover domain from `sdk_config.json` `pages_domain_id` (domain display name: "development domain"). `pages_status` is not set, so the status is DRAFT. No domain or subdomain was created.

Summary: 22 terms, 22 created, 0 updated, 0 unchanged, 0 errors.

Verification after the run:
* Listing the domain's pages over REST returned 22 pages. All 22 page ids below are among them, all are `DRAFT`, all have the target domain, and their display names match the 22 parsed terms exactly.
* A second dry run reported all 22 terms `unchanged` with the same page ids (idempotent).

The subdomain column is the term's front-matter `subdomain`. Subdomains are not created as Discover objects (design decision 2: opt-in). The proposal stays in `docs/research/05_domain_subdomain_proposal.md`.

| Term | Action | Page id | Status | Subdomain | Error |
| --- | --- | --- | --- | --- | --- |
| Accident Year | created | 23c11977-a52c-474d-872a-6e6ee82910e8 | DRAFT | loss_ratio | |
| Average Claim Severity | created | 39208250-1ed5-401d-8984-ab57da411957 | DRAFT | claims | |
| Claim Frequency | created | 91f92708-a3be-47e1-ad81-6f9fcf540df4 | DRAFT | claims | |
| Claim Status | created | fec81759-5362-44b0-a682-54261b7a0ff8 | DRAFT | claims | |
| Conveyance | created | e92d494c-eabc-4f1b-9fcc-c734794fb216 | DRAFT | claims | |
| Deposit Premium | created | abe76003-7405-42e5-8b63-a277253af21b | DRAFT | loss_ratio | |
| Earned Premium | created | 7302151d-0eb8-4a11-8d3c-254b8171b14e | DRAFT | loss_ratio | |
| General Average | created | 0dae42e2-8382-4f64-b353-8f4403d43488 | DRAFT | claims | |
| Incurred Loss | created | 5b79a9ad-a363-4ed1-baa5-9ca35580ce05 | DRAFT | claims | |
| Loss Ratio | created | 5d3bd872-aed6-4a63-bca3-7333c0ee6dab | DRAFT | loss_ratio | |
| Net Loss Ratio | created | bb1b382d-5b04-455b-aaf3-3ec7028c2e79 | DRAFT | loss_ratio | |
| Open Cover | created | 2835d19d-c017-4a6b-92b5-e2cb10bdacfc | DRAFT | loss_ratio | |
| Outstanding Claim Reserve | created | de2df5b4-883c-4e5f-a405-ab5c0ee88460 | DRAFT | claims | |
| Paid Loss | created | 2377a2f9-e181-4ac4-9bf5-0349dbb10ad5 | DRAFT | claims | |
| Paid Loss Ratio | created | 7fbed7a3-b283-46d6-ae70-a0fd6440e38b | DRAFT | loss_ratio | |
| Paid-to-Incurred Ratio | created | 933bbac8-b730-4d9c-832a-1fbecc4c5fb8 | DRAFT | claims | |
| Particular Average | created | 8c03bbfd-9af1-4575-bb26-cfc29e7604ae | DRAFT | claims | |
| Recoveries | created | 6b8d092f-eb7a-4a48-8ac7-a64c325402aa | DRAFT | claims | |
| Reporting Currency Conversion | created | 2ddb0b47-dd7b-48ea-a530-7eacc1299d03 | DRAFT | loss_ratio | |
| Subscription Line | created | 6eeebde6-035b-4925-9a63-52555f469ab7 | DRAFT | loss_ratio | |
| Underwriting Year | created | 43bfdd1c-df0a-4892-8361-cd38308a2f35 | DRAFT | loss_ratio | |
| Written Premium | created | 35320814-8098-4a52-be9c-bd68cdfe20cd | DRAFT | loss_ratio | |

Page ids for the tuning stage: the `Page id` column above (REST name `pages/<id>`).
