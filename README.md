# Analytics Engineer Assignment

## Overview

This project builds a dbt pipeline to calculate Monthly Recurring Revenue (MRR) for the business, broken down by calendar month, school use case, and customer country. The final output is a mart that spreads invoice revenue across the months covered by each billing period, instead of recognizing the full amount only in the invoice month. This follows the core requirement of the assignment. :contentReference[oaicite:0]{index=0}

## Source data

The source data for this project was provided as CSV files and loaded into the warehouse using dbt seeds. These seed files represent the raw input entities used throughout the pipeline:

- `invoices`
- `customers`
- `products`
- `subscriptions`
- `schools`

I treated these seeded tables as the starting point of the transformation flow and built the staging models on top of them. :contentReference[oaicite:1]{index=1}

## How I structured the project

I followed a three-layer dbt structure: **staging**, **intermediate**, and **mart**.

### Staging layer

The staging layer is where I standardized the raw seed data loaded from the CSV files through dbt seeds. In this layer I kept the original grain of each source table and applied light transformations such as:

- casting columns to the right data types
- standardizing names
- keeping the models clean and reusable downstream

The staging models are:

- `stg_invoices`
- `stg_customers`
- `stg_products`
- `stg_subscriptions`
- `stg_schools`

I also added schema tests in this layer, such as `not_null`, `unique`, `relationships`, and `accepted_values`.

### Intermediate layer

The intermediate layer contains the main business logic.

In this layer I:

- joined invoice data with customer, subscription, school, and product information
- created a monthly date spine using `generate_series` in Postgres
- expanded each invoice into the calendar months covered by its billing period
- allocated the invoice amount evenly across those months

The main intermediate models are:

- `int_months`
- `int_invoice_enriched`
- `int_invoice_months`

The `int_months` model acts as a reusable month date table and supports the monthly amortization logic in a cleaner and more modular way.

### Mart layer

The mart layer contains the final reporting-ready output.

The final model is:

- `fct_mrr_by_use_case_country_month`

This model aggregates the allocated invoice revenue to the required grain:

- `month`
- `use_case`
- `country`

and returns:

- `mrr_usd`

This matches the requested output of one row per school use case, per country, per calendar month. :contentReference[oaicite:2]{index=2}

## Why I used this structure

I chose this structure because it keeps the project modular and easier to follow. The staging layer handles source cleanup, the intermediate layer handles business logic, and the mart layer exposes the final analytical output.

Using separate staging, intermediate, and mart layers also improves modularity and makes each step of the pipeline easier to test, validate, debug, and maintain independently.

I also followed the practice of keeping documentation and tests close to each model. In this project, each SQL model has its own dedicated YAML file. I prefer this approach because it keeps model definitions, documentation, and tests easier to maintain as the project grows.

## Revenue allocation logic

The main requirement in the assignment is that revenue should be distributed across the months covered by the billing period, not grouped only by invoice date. :contentReference[oaicite:3]{index=3}

For that reason, I used the invoice billing period dates as the source of truth for allocation. For each invoice, I:

1. identified the covered calendar months
2. counted how many months were covered
3. divided the invoice amount evenly across those months

This way, a quarterly or annual invoice contributes revenue to all covered months instead of overstating the month in which it was issued.

## How I handled negative invoices

The assignment mentions that negative invoice amounts may represent credit notes or mid-term subscription adjustments. :contentReference[oaicite:4]{index=4}

I handled negative invoices using the same allocation logic as positive ones:

- I preserved the negative sign
- I allocated the amount across the months covered by the negative invoice’s billing period

I chose this because it keeps the logic consistent and makes the result easier to reconcile back to source invoices.

## Testing

I used both YAML schema tests and a singular SQL test.

### YAML tests

I used YAML for the standard dbt tests, such as:

- `not_null`
- `unique`
- `relationships`
- `accepted_values`

These help validate the structure and integrity of the models.

### SQL test

I added a singular SQL test to validate the grain of the final mart and confirm that it contains only one row per `month`, `use_case`, and `country`.

## Assumptions

A few parts of the assignment were open to interpretation, so I made the following assumptions.

### Billing period dates are the source of truth

I assumed that `billing_start_date` and `billing_end_date` define the service window that should be used for allocation.

### Allocation is monthly, not daily

I allocated revenue evenly across calendar months rather than prorating by exact days. I chose this because the requested output is monthly MRR and the assignment example is expressed in monthly terms. :contentReference[oaicite:5]{index=5}

### Negative invoices follow the same allocation rule

I assumed that negative invoices should be allocated over their own billing periods rather than treated as one-off adjustments in invoice month.

### Current attributes are used for attribution

For this exercise, I used the available values from the provided tables to assign `country` and `use_case`.

## Improvements I would consider in production

If this pipeline were going into production, I would consider a few extensions.

### Slowly changing dimensions

If attributes such as `country` or `use_case` need historical tracking, I would consider implementing SCD Type 2 logic or dbt snapshots so that MRR is attributed according to the values that were valid at the time.

### Hashed surrogate keys

If SCD Type 2 were introduced, hashed IDs or surrogate keys could be useful for managing historical dimension versions more reliably. In this assignment I kept the natural keys because the source identifiers were clear and the scope was limited, but hashing keys could be a good technique in a more advanced historical model.

### Error tables / audit tables

If there were a need to keep track of problematic records instead of only failing tests, I would create dedicated error or audit tables per entity. This would help capture invalid records and keep them available for inspection and troubleshooting.

### Configuration-driven framework

If this pipeline needed to scale across more entities, I would consider introducing a configuration table in the database to store metadata per entity, such as load strategy, key columns, watermark fields, validation rules, and historical tracking settings. This would make the framework more reusable and easier to extend without repeating the same logic across many models.

### Incremental processing

For larger volumes, I would also evaluate incremental materializations, especially on heavier intermediate or fact-like models.

### Clarifying billing date semantics

In production, I would confirm whether `billing_end_date` should be interpreted as inclusive or exclusive, because that can affect month expansion in edge cases.

## Final output

The final output model is:

`fct_mrr_by_use_case_country_month`

It contains:

- `month`
- `use_case`
- `country`
- `mrr_usd`
