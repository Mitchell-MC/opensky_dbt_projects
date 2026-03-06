WITH source AS (
    SELECT DISTINCT
        icao,
        name,
        city,
        country,
        latitude,
        longitude
    FROM {{ source('HITESH', 'OPENSKY_AIRPORTS') }}
)
SELECT * FROM source
