
  create or replace   view DATAEXPERT_STUDENT.HITESH.opensky_airspace_heatmap
  
   as (
    -- opensky_airspace_heatmap.sql
-- Aircraft density heatmap data by grid cell and time.

SELECT
    d.snapshot_time,
    d.snapshot_timestamp,
    d.lat_bucket,
    d.lon_bucket,
    d.grid_id,
    d.aircraft_count,
    d.airborne_count,
    d.on_ground_count,
    d.pct_airborne,
    ROUND(d.avg_velocity, 1) AS avg_velocity_ms,
    ROUND(d.avg_velocity * 1.94384, 1) AS avg_velocity_knots,
    ROUND(d.avg_altitude, 0) AS avg_altitude_m,
    ROUND(d.avg_altitude * 3.28084, 0) AS avg_altitude_ft,
    CASE
        WHEN d.aircraft_count >= 100 THEN 'Very High'
        WHEN d.aircraft_count >= 50 THEN 'High'
        WHEN d.aircraft_count >= 20 THEN 'Medium'
        WHEN d.aircraft_count >= 5 THEN 'Low'
        ELSE 'Sparse'
    END AS density_level,
    -- Center of the grid cell (for map pin placement)
    d.lat_bucket + 2.5 AS grid_center_lat,
    d.lon_bucket + 2.5 AS grid_center_lon
FROM DATAEXPERT_STUDENT.HITESH.int_airspace_density d
  );

