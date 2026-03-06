
  create or replace   view DATAEXPERT_STUDENT.HITESH.int_airport_traffic
  
   as (
    -- int_airport_traffic.sql
-- Combines arrivals and departures per airport per day.

WITH arrival_counts AS (
    SELECT
        queried_airport AS airport_icao,
        DATE_TRUNC('day', arrival_time) AS traffic_date,
        COUNT(*) AS arrival_count,
        COUNT(DISTINCT icao24) AS unique_arriving_aircraft,
        AVG(flight_duration_seconds) AS avg_arrival_flight_duration
    FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_arrivals
    WHERE arrival_time IS NOT NULL
    GROUP BY queried_airport, DATE_TRUNC('day', arrival_time)
),

departure_counts AS (
    SELECT
        queried_airport AS airport_icao,
        DATE_TRUNC('day', departure_time) AS traffic_date,
        COUNT(*) AS departure_count,
        COUNT(DISTINCT icao24) AS unique_departing_aircraft,
        AVG(flight_duration_seconds) AS avg_departure_flight_duration
    FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_departures
    WHERE departure_time IS NOT NULL
    GROUP BY queried_airport, DATE_TRUNC('day', departure_time)
),

combined AS (
    SELECT
        COALESCE(a.airport_icao, d.airport_icao) AS airport_icao,
        COALESCE(a.traffic_date, d.traffic_date) AS traffic_date,
        COALESCE(a.arrival_count, 0) AS arrival_count,
        COALESCE(d.departure_count, 0) AS departure_count,
        COALESCE(a.arrival_count, 0) + COALESCE(d.departure_count, 0) AS total_movements,
        a.unique_arriving_aircraft,
        d.unique_departing_aircraft,
        a.avg_arrival_flight_duration,
        d.avg_departure_flight_duration
    FROM arrival_counts a
    FULL OUTER JOIN departure_counts d
        ON a.airport_icao = d.airport_icao
        AND a.traffic_date = d.traffic_date
)

SELECT
    c.*,
    ap.name AS airport_name,
    ap.city,
    ap.country
FROM combined c
LEFT JOIN DATAEXPERT_STUDENT.HITESH.stg_opensky_airports ap
    ON c.airport_icao = ap.icao
  );

