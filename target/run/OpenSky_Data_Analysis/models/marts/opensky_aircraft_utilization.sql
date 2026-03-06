
  create or replace   view DATAEXPERT_STUDENT.HITESH.opensky_aircraft_utilization
  
   as (
    -- opensky_aircraft_utilization.sql
-- Daily utilization metrics per aircraft.

SELECT
    a.icao24,
    a.activity_date,
    a.total_flights,
    a.unique_departure_airports,
    a.unique_arrival_airports,
    ROUND(a.total_flight_seconds / 3600.0, 2) AS total_flight_hours,
    ROUND(a.avg_flight_duration_seconds / 60.0, 1) AS avg_flight_minutes,
    a.first_departure,
    a.last_arrival,
    a.callsigns_used,
    -- Utilization: % of the day spent in the air
    ROUND(
        a.total_flight_seconds * 100.0 / 86400.0, 1
    ) AS daily_utilization_pct,
    CASE
        WHEN a.total_flights >= 6 THEN 'Heavy'
        WHEN a.total_flights >= 3 THEN 'Medium'
        ELSE 'Light'
    END AS usage_tier
FROM DATAEXPERT_STUDENT.HITESH.int_aircraft_activity a
  );

