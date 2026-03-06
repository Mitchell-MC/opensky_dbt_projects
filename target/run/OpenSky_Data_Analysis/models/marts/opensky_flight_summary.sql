
  create or replace   view DATAEXPERT_STUDENT.HITESH.opensky_flight_summary
  
   as (
    -- opensky_flight_summary.sql
-- One row per completed flight with route, duration, and distance.

SELECT
    r.icao24,
    r.callsign,
    r.departure_time,
    r.arrival_time,
    r.flight_duration_minutes,
    r.flight_duration_hours,
    r.route,
    r.est_departure_airport,
    r.departure_airport_name,
    r.departure_city,
    r.departure_country,
    r.est_arrival_airport,
    r.arrival_airport_name,
    r.arrival_city,
    r.arrival_country,
    r.estimated_distance_km,
    CASE
        WHEN r.estimated_distance_km IS NOT NULL AND r.flight_duration_hours > 0 THEN
            ROUND(r.estimated_distance_km / r.flight_duration_hours, 1)
        ELSE NULL
    END AS avg_ground_speed_kmh,
    CASE
        WHEN r.flight_duration_minutes < 60 THEN 'Short-haul'
        WHEN r.flight_duration_minutes < 180 THEN 'Medium-haul'
        WHEN r.flight_duration_minutes < 420 THEN 'Long-haul'
        ELSE 'Ultra-long-haul'
    END AS haul_category,
    CASE
        WHEN r.departure_country = r.arrival_country THEN 'Domestic'
        ELSE 'International'
    END AS flight_type,
    DATE_TRUNC('day', r.departure_time) AS flight_date
FROM DATAEXPERT_STUDENT.HITESH.int_flight_routes r
WHERE r.departure_time IS NOT NULL
  );

