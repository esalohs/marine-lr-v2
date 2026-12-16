# Reconciliation controls

Profiles written by session 21 (wave d1). One profile per control declared in `project.yaml` (via `docs/plans/de_sources.json`).

| Control | Profile | Authority | Tolerance | Keys | Measures | Currency | as_of |
|---|---|---|---|---|---|---|---|
| client_incurred_claims | [client_incurred_claims.md](client_incurred_claims.md) | authoritative | relative 0.001, absolute 1.0 | client_id, underwriting_year, currency_code | incurred, paid, outstanding | native | 2026-12-10 |

`authoritative` controls are ground truth for Gate 2; `reference` controls (none declared) would be compared informationally.
