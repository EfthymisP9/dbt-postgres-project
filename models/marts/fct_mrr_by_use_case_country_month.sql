SELECT
    month,
    use_case,
    country,
    sum(allocated_mrr_usd) AS mrr_usd
FROM {{ ref('int_invoice_months') }}
GROUP BY 1, 2, 3