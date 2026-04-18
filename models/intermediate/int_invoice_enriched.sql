WITH invoices AS (
    SELECT * FROM {{ ref('stg_invoices') }}
),
customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),
subscriptions AS (
    SELECT * FROM {{ ref('stg_subscriptions') }}
),
schools AS (
    SELECT * FROM {{ ref('stg_schools') }}
),
products AS (
    SELECT * FROM {{ ref('stg_products') }}
)

SELECT
    i.invoice_id,
    i.customer_id,
    i.subscription_id,
    i.product_id,
    i.invoice_date,
    i.billing_start_date,
    i.billing_end_date,
    i.amount_usd,
    c.country,
    s.school_id,
    sc.use_case,
    p.billing_frequency
FROM invoices i
LEFT JOIN customers c
    ON i.customer_id = c.customer_id
LEFT JOIN subscriptions s
    ON i.subscription_id = s.subscription_id
LEFT JOIN schools sc
    ON s.school_id = sc.school_id
LEFT JOIN products p
    ON i.product_id = p.product_id