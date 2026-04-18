SELECT
    CAST(customer_id AS TEXT) AS customer_id,
    company_name,
    country,
    default_billing_method
FROM {{ ref('customers') }}