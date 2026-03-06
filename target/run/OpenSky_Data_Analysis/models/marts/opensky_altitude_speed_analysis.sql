
  create or replace   view DATAEXPERT_STUDENT.HITESH.opensky_altitude_speed_analysis
  
   as (
    -- opensky_altitude_speed_analysis.sql
-- Aggregated altitude/speed profile analysis per tracked flight.

WITH flight_profiles AS (
    SELECT
        icao24,
        callsign,
        start_time,
        end_time,
        COUNT(*) AS total_waypoints,
        MIN(baro_altitude) AS min_altitude_m,
        MAX(baro_altitude) AS max_altitude_m,
        AVG(baro_altitude) AS avg_altitude_m,
        -- Phase-based altitude averages
        AVG(CASE WHEN estimated_phase = 'CLIMB' THEN baro_altitude END) AS avg_climb_altitude,
        AVG(CASE WHEN estimated_phase = 'CRUISE' THEN baro_altitude END) AS avg_cruise_altitude,
        AVG(CASE WHEN estimated_phase = 'DESCENT' THEN baro_altitude END) AS avg_descent_altitude,
        -- Vertical rates by phase
        AVG(CASE WHEN estimated_phase = 'CLIMB' THEN vertical_rate_mps END) AS avg_climb_rate,
        AVG(CASE WHEN estimated_phase = 'DESCENT' THEN vertical_rate_mps END) AS avg_descent_rate,
        -- Waypoint counts by phase
        SUM(CASE WHEN estimated_phase = 'CLIMB' THEN 1 ELSE 0 END) AS climb_waypoints,
        SUM(CASE WHEN estimated_phase = 'CRUISE' THEN 1 ELSE 0 END) AS cruise_waypoints,
        SUM(CASE WHEN estimated_phase = 'DESCENT' THEN 1 ELSE 0 END) AS descent_waypoints
    FROM DATAEXPERT_STUDENT.HITESH.int_altitude_profiles
    WHERE baro_altitude IS NOT NULL
    GROUP BY icao24, callsign, start_time, end_time
)

SELECT
    *,
    ROUND(max_altitude_m * 3.28084, 0) AS max_altitude_ft,
    ROUND(avg_cruise_altitude * 3.28084, 0) AS avg_cruise_altitude_ft,
    ROUND(avg_climb_rate, 2) AS avg_climb_rate_mps,
    ROUND(avg_descent_rate, 2) AS avg_descent_rate_mps,
    end_time - start_time AS track_duration_seconds,
    ROUND((end_time - start_time) / 60.0, 1) AS track_duration_minutes,
    CASE
        WHEN avg_cruise_altitude IS NOT NULL AND avg_cruise_altitude > 10000 THEN 'Jet'
        WHEN avg_cruise_altitude IS NOT NULL AND avg_cruise_altitude > 3000 THEN 'Turboprop'
        ELSE 'Light/Helicopter'
    END AS estimated_aircraft_class
FROM flight_profiles
  );

