WITH source AS (
    SELECT DISTINCT
        icao,
        name,
        city,
        country,
        latitude,
        longitude
    FROM DATAEXPERT_STUDENT.HITESH.OPENSKY_AIRPORTS
)
SELECT * FROM source