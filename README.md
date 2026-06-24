# dbt Olist Analytics Engineering Project

A production-style analytics engineering project built on the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), transforming raw e-commerce data in Snowflake into tested, documented, business-ready fact and dimension tables using dbt Core.

This isn't a copy-pasted tutorial project — every model was built layer by layer, and every bug below was a real one, debugged against live data in Snowflake.

## Tech Stack

- **Warehouse:** Snowflake
- **Transformation:** dbt Core
- **Language:** SQL, Jinja
- **IDE:** VS Code
- **Version Control:** Git / GitHub

## Architecture

```
RAW (Snowflake)
├── raw_customers ──────────→ stg_customers ──→ int_customer_orders ──→ dim_customers ──→ snap_customers
├── raw_orders ──────────────┐                                                              │
├── raw_order_items ─────────┤──→ int_orders_enriched ──→ fact_orders ──→ customer_revenue_dashboard
├── raw_order_payments ──────┘                                              ↑
├── raw_products ──→ stg_products                                          │
└── raw_sellers ──→ stg_sellers                                    dim_customers
```

**Layers:**

| Layer | Models | Materialization | Purpose |
|---|---|---|---|
| Staging | 6 | View | Clean, rename, and cast raw source columns 1:1 |
| Intermediate | 2 | View | Join and aggregate staging models, apply business logic |
| Marts | 2 (+1 incremental experiment) | Table | Final fact/dimension tables for BI consumption |
| Snapshots | 1 | SCD Type 2 | Track customer address changes over time |

## Project Structure

```
models/
├── staging/          # stg_customers, stg_orders, stg_order_items,
│                      # stg_order_payments, stg_products, stg_sellers
├── intermediate/      # int_orders_enriched, int_customer_orders
├── marts/             # fact_orders, dim_customers
└── exposures.yml      # downstream BI dashboard documentation
macros/
└── safe_divide.sql    # reusable safe division logic
snapshots/
└── snap_customers.sql # SCD Type 2 on customer address history
tests/
└── assert_positive_order_value.sql
```

## What This Project Demonstrates

### 1. Reading raw data critically, not trusting it

The Olist raw schema has a genuinely misleading naming convention: `customer_id` is actually an **order-scoped** key (a customer gets a new one per order), while `customer_unique_id` is the true person-level identifier. Rather than inherit that confusion downstream, the staging layer renames these on the way in — `customer_unique_id → customer_id`, `customer_id → customer_order_record_id` — so every model built afterward uses honest, unambiguous naming. This decision was caught by questioning the raw data, not by following a tutorial's column names.

### 2. Implementing SCD Type 2 — and proving it works, not just writing it

`snap_customers` tracks customer address changes over time using dbt's `check` snapshot strategy (chosen deliberately over `timestamp`, since no reliable "last modified" column exists in the source data). To confirm the mechanism actually worked rather than assuming the syntax was correct, I manually updated a real customer's city directly in the raw table, reran the pipeline, and verified the snapshot produced exactly two rows for that customer — the closed historical record and the new current one — matching the predicted SCD Type 2 behavior before checking the actual output.

### 3. Knowing when *not* to use an advanced pattern

After building a working `fact_orders_incremental` model, the more important finding was recognizing it was the wrong tool for this dataset. Incremental models only re-process rows past a tracked "last changed" timestamp — but Olist's order data has no column that reliably updates on every status change, meaning an incremental strategy here could silently miss updates forever. For a static ~100K-row dataset with no new data arriving, a full `table` rebuild is the simpler, lower-risk, and more honest choice. Recognizing when added complexity isn't justified by the problem at hand mattered more than building the "more advanced" solution.

## Other Real Bugs Caught & Fixed

- **Grain mismatch:** `int_customer_orders` initially grouped by an order-scoped key instead of the true customer key, silently producing duplicate customer rows — caught by a failing `unique` test, fixed with a `ROW_NUMBER()` window function to select each customer's most recent address.
- **Join-anchoring bug:** A multi-table join chain was anchored against an intermediate join result instead of the base table, which could have silently dropped valid orders with no payment recorded yet (COD, deferred payment) had the chain been built differently.
- **YAML config typo masquerading as a data bug:** An `accepted_values` test failed; the data was actually correct — a single misspelled value in the test's YAML config (`unavialable` vs `unavailable`) was the real cause.
- **Silent Jinja failure:** A macro typo (`denomintor` instead of `denominator`) compiled to an empty SQL expression with no error thrown at all — caught by inspecting the compiled SQL directly rather than trusting the macro call.

## Testing & Documentation

- 11 dbt tests (generic + singular), covering uniqueness, referential integrity, accepted values, and a custom business-rule test (`total_price >= 0`)
- Full column and model-level documentation via `schema.yml`, generating a searchable `dbt docs` site with complete lineage from raw sources through to the downstream BI exposure

## Running This Project

```bash
dbt deps          # install packages (dbt-utils)
dbt run           # build all models
dbt test          # run all tests
dbt snapshot      # capture SCD Type 2 history
dbt docs generate && dbt docs serve   # view docs + lineage graph
```

Requires a `profiles.yml` (not included — connect to your own Snowflake instance) with a database containing the Olist raw tables loaded into a `raw` schema.