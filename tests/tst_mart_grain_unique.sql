SELECT
    month,
    use_case,
    country,
    COUNT(*) AS row_count
FROM {{ ref('fct_mrr_by_use_case_country_month') }}
GROUP BY month,
         use_case,
         country,
HAVING COUNT(*) > 1