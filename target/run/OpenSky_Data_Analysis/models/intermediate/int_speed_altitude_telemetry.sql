
  create or replace   view DATAEXPERT_STUDENT.HITESH.int_speed_altitude_telemetry
  
   as (
    -- int_speed_altitude_telemetry.sql
-- Correlates speed and altitude from state vectors per aircraft snapshot.

SELECT
    icao24,
    callsign,
    origin_country,
    snapshot_time,
    snapshot_timestamp,
    latitude,
    longitude,
    velocity,
    ROUND(velocity * 1.94384, 1) AS velocity_knots,   -- m/s → knots
    ROUND(velocity * 3.6, 1) AS velocity_kmh,          -- m/s → km/h
    baro_altitude,
    ROUND(baro_altitude * 3.28084, 0) AS baro_altitude_ft,  -- m → feet
    geo_altitude,
    ROUND(geo_altitude * 3.28084, 0) AS geo_altitude_ft,
    vertical_rate,
    true_track,
    on_ground,
    squawk,
    CASE
        WHEN on_ground = TRUE THEN 'GROUND'
        WHEN baro_altitude IS NULL THEN 'UNKNOWN'
        WHEN baro_altitude < 3048 THEN 'LOW'       -- < 10,000 ft
        WHEN baro_altitude < 7620 THEN 'MEDIUM'     -- < 25,000 ft
        ELSE 'HIGH'                                  -- ≥ 25,000 ft
    END AS altitude_band,
    CASE
        WHEN vertical_rate IS NULL THEN 'UNKNOWN'
        WHEN vertical_rate > 1.0 THEN 'CLIMBING'
        WHEN vertical_rate < -1.0 THEN 'DESCENDING'
        ELSE 'LEVEL'
    END AS vertical_phase,
    CASE
        WHEN velocity IS NULL THEN 'UNKNOWN'
        WHEN velocity < 50 THEN 'SLOW'
        WHEN velocity < 150 THEN 'MODERATE'
        WHEN velocity < 250 THEN 'FAST'
        ELSE 'VERY_FAST'
    END AS speed_category
FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_state_vectors
WHERE latitude IS NOT NULL AND longitude IS NOT NULL
  );

