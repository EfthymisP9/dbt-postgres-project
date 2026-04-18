SELECT
    CAST(product_id AS TEXT) AS product_id,
    product_name,
    billing_frequency
FROM {{ ref('products') }}