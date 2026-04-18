WITH invoice_enriched AS (
    SELECT * FROM {{ ref('int_invoice_enriched') }}
),
months AS (
    SELECT * FROM {{ ref('int_months') }}
),

invoice_months AS (
    SELECT
        i.invoice_id,
        i.customer_id,
        i.subscription_id,
        i.product_id,
        i.invoice_date,
        i.billing_start_date,
        i.billing_end_date,
        i.amount_usd,
        i.country,
        i.use_case,
        m.month
    FROM invoice_enriched i
    JOIN months m
      ON m.month >= date_trunc('month', i.billing_start_date)::DATE
     AND m.month <= date_trunc('month', i.billing_end_date)::DATE
),

month_counts AS (
    SELECT
        invoice_id,
        COUNT(*) as months_covered
    FROM invoice_months
    GROUP BY 1
)

SELECT
    im.invoice_id,
    im.customer_id,
    im.subscription_id,
    im.product_id,
    im.invoice_date,
    im.billing_start_date,
    im.billing_end_date,
    im.amount_usd,
    im.country,
    im.use_case,
    im.month,
    mc.months_covered,
    im.amount_usd / NULLIF(mc.months_covered, 0) AS allocated_mrr_usd
FROM invoice_months im
JOIN month_counts mc
  ON im.invoice_id = mc.invoice_id