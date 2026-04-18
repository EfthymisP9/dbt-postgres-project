WITH allocated AS (
    SELECT
        invoice_id,
        ROUND(SUM(allocated_mrr_usd), 2) AS allocated_total
    FROM {{ ref('int_invoice_months') }}
    GROUP BY 1
),
source_data AS (
    SELECT
        invoice_id,
        ROUND(amount_usd, 2) AS source_amount
    FROM {{ ref('stg_invoices') }}
)

SELECT
    s.invoice_id,
    s.source_amount,
    a.allocated_total
FROM source_data s
JOIN allocated a
    ON s.invoice_id = a.invoice_id
WHERE s.source_amount <> a.allocated_total