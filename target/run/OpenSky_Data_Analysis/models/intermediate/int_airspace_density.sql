
  create or replace   view DATAEXPERT_STUDENT.HITESH.int_airspace_density
  
   as (
    -- int_airspace_density.sql
-- Measures aircraft density per time snapshot, aggregated into grid cells.
-- Grid cells are 5° × 5° latitude/longitude buckets.

WITH grid_cells AS (
    SELECT
        snapshot_time,
        snapshot_timestamp,
        FLOOR(latitude / 5) * 5 AS lat_bucket,
        FLOOR(longitude / 5) * 5 AS lon_bucket,
        COUNT(*) AS aircraft_count,
        AVG(velocity) AS avg_velocity,
        AVG(baro_altitude) AS avg_altitude,
        SUM(CASE WHEN on_ground = TRUE THEN 1 ELSE 0 END) AS on_ground_count,
        SUM(CASE WHEN on_ground = FALSE THEN 1 ELSE 0 END) AS airborne_count
    FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_state_vectors
    WHERE latitude IS NOT NULL AND longitude IS NOT NULL
    GROUP BY snapshot_time, snapshot_timestamp, lat_bucket, lon_bucket
)

SELECT
    *,
    CONCAT(lat_bucket, ',', lon_bucket) AS grid_id,
    ROUND(airborne_count * 100.0 / NULLIF(aircraft_count, 0), 1) AS pct_airborne
FROM grid_cells
  );

