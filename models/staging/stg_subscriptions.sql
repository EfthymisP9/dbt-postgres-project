SELECT
    CAST(subscription_id AS TEXT) AS subscription_id,
    CAST(subscription_type AS TEXT) AS subscription_type,
    CAST(school_id AS TEXT) AS school_id,
    CAST(billing_method AS TEXT) AS billing_method,
    CAST(status AS TEXT) AS status,
    CAST(start_date AS DATE) AS start_date,
    CAST(billed_until_date AS DATE) AS billed_until_date
FROM {{ ref('subscriptions') }}