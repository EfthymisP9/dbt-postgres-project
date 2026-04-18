WITH months AS (

    SELECT
        generate_series(
            DATE '2020-01-01',
            DATE '2030-12-01',
            INTERVAL '1 MONTH'
        )::date as month

)

SELECT `month`
FROM months