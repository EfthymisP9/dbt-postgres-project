SELECT
    month,
    use_case,
    country,
    SUM(allocated_mrr_usd) AS mrr_usd
FROM {{ ref('int_invoice_months') }}
GROUP BY
    month,
    use_case,
    country