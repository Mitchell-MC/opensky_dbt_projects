
  create or replace   view DATAEXPERT_STUDENT.HITESH.int_ground_vs_airborne
  
   as (
    -- int_ground_vs_airborne.sql
-- Snapshot-level breakdown of ground vs. airborne aircraft by country.

SELECT
    snapshot_time,
    snapshot_timestamp,
    origin_country,
    COUNT(*) AS total_aircraft,
    SUM(CASE WHEN on_ground = TRUE THEN 1 ELSE 0 END) AS ground_count,
    SUM(CASE WHEN on_ground = FALSE THEN 1 ELSE 0 END) AS airborne_count,
    ROUND(
        SUM(CASE WHEN on_ground = FALSE THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0), 1
    ) AS pct_airborne,
    AVG(CASE WHEN on_ground = FALSE THEN velocity ELSE NULL END) AS avg_airborne_velocity,
    AVG(CASE WHEN on_ground = FALSE THEN baro_altitude ELSE NULL END) AS avg_airborne_altitude,
    MAX(CASE WHEN on_ground = FALSE THEN velocity ELSE NULL END) AS max_velocity,
    MAX(CASE WHEN on_ground = FALSE THEN baro_altitude ELSE NULL END) AS max_altitude
FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_state_vectors
GROUP BY snapshot_time, snapshot_timestamp, origin_country
  );

