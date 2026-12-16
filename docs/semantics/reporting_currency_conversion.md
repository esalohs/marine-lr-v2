---
term: Reporting Currency Conversion
synonyms: [FX conversion, USD conversion, original currency]
domain: marine_cargo_loss_ratio
subdomain: loss_ratio
related_terms: [Loss Ratio, Incurred Loss]
sources: ['https://www.ifrs.org/content/dam/ifrs/publications/pdf-standards/english/2024/issued/part-a/ias-21-the-effects-of-changes-in-foreign-exchange-rates.pdf#page=9']
---
## Definition

Translating original-currency amounts to the reporting currency (USD); IAS 21 uses the transaction-date spot rate for transactions and the closing rate for monetary balances.

## Business context

The request asks for both original currency and USD; amounts must never be summed across currencies unconverted.

## Data usage

Source tables: raw.fx_rates

amount x rate_to_usd for the latest effective_date on or before the valuation date, for the chosen rate_type (comments name one as report default).

## Values from EDA

values_from_eda: true

Columns: raw.fx_rates.rate_type, currency_code
