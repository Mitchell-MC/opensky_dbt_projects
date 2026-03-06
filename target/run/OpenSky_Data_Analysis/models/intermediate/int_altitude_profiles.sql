
  create or replace   view DATAEXPERT_STUDENT.HITESH.int_altitude_profiles
  
   as (
    -- int_altitude_profiles.sql
-- Altitude and speed profile along each tracked flight trajectory.

WITH waypoints_ordered AS (
    SELECT
        icao24,
        callsign,
        start_time,
        end_time,
        track_timestamp,
        waypoint_timestamp,
        latitude,
        longitude,
        baro_altitude,
        true_track,
        on_ground,
        ROW_NUMBER() OVER (
            PARTITION BY icao24, start_time
            ORDER BY track_timestamp
        ) AS waypoint_seq,
        COUNT(*) OVER (
            PARTITION BY icao24, start_time
        ) AS total_waypoints,
        LAG(baro_altitude) OVER (
            PARTITION BY icao24, start_time
            ORDER BY track_timestamp
        ) AS prev_altitude,
        LAG(track_timestamp) OVER (
            PARTITION BY icao24, start_time
            ORDER BY track_timestamp
        ) AS prev_timestamp
    FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_tracks
),

with_rates AS (
    SELECT
        *,
        CASE
            WHEN prev_altitude IS NOT NULL AND prev_timestamp IS NOT NULL
                AND track_timestamp - prev_timestamp > 0
            THEN ROUND(
                (baro_altitude - prev_altitude) /
                (track_timestamp - prev_timestamp), 2
            )
            ELSE NULL
        END AS vertical_rate_mps,
        CASE
            WHEN waypoint_seq <= total_waypoints * 0.25 THEN 'CLIMB'
            WHEN waypoint_seq >= total_waypoints * 0.75 THEN 'DESCENT'
            ELSE 'CRUISE'
        END AS estimated_phase
    FROM waypoints_ordered
)

SELECT * FROM with_rates
  );

