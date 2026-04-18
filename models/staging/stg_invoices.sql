SELECT
    CAST(invoice_id AS TEXT) AS invoice_id,
    CAST(customer_id AS TEXT) AS customer_id,
    CAST(subscription_id AS TEXT) AS subscription_id,
    CAST(product_id AS TEXT) AS product_id,
    CAST(invoice_date AS DATE) AS invoice_date,
    CAST(billing_start_date AS DATE) AS billing_start_date,
    CAST(billing_end_date AS DATE) AS billing_end_date,
    CAST(amount_usd AS NUMERIC(10, 2)) AS amount_usd
FROM {{ ref('invoices') }}