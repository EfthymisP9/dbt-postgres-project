SELECT
    CAST(school_id AS TEXT) AS school_id,
    CAST(school_name AS TEXT) AS school_name,
    CAST(use_case AS TEXT) AS use_case
FROM {{ ref('schools') }}