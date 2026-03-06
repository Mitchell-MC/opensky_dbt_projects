
  create or replace   view DATAEXPERT_STUDENT.HITESH.int_aircraft_activity
  
   as (
    -- int_aircraft_activity.sql
-- Aggregates daily activity per aircraft (ICAO24).

SELECT
    icao24,
    DATE_TRUNC('day', departure_time) AS activity_date,
    COUNT(*) AS total_flights,
    COUNT(DISTINCT est_departure_airport) AS unique_departure_airports,
    COUNT(DISTINCT est_arrival_airport) AS unique_arrival_airports,
    SUM(flight_duration_seconds) AS total_flight_seconds,
    AVG(flight_duration_seconds) AS avg_flight_duration_seconds,
    MIN(departure_time) AS first_departure,
    MAX(arrival_time) AS last_arrival,
    LISTAGG(DISTINCT COALESCE(callsign, ''), ', ') AS callsigns_used
FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_flights
WHERE departure_time IS NOT NULL
GROUP BY icao24, DATE_TRUNC('day', departure_time)
  );

