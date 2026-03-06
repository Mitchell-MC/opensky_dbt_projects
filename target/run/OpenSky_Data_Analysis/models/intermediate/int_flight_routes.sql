
  create or replace   view DATAEXPERT_STUDENT.HITESH.int_flight_routes
  
   as (
    -- int_flight_routes.sql
-- Enriches flights with airport names and computes route-level metrics.

WITH flights_with_airports AS (
    SELECT
        f.icao24,
        f.callsign,
        f.first_seen,
        f.last_seen,
        f.departure_time,
        f.arrival_time,
        f.flight_duration_seconds,
        f.est_departure_airport,
        f.est_arrival_airport,
        dep.name AS departure_airport_name,
        dep.city AS departure_city,
        dep.country AS departure_country,
        dep.latitude AS departure_lat,
        dep.longitude AS departure_lon,
        arr.name AS arrival_airport_name,
        arr.city AS arrival_city,
        arr.country AS arrival_country,
        arr.latitude AS arrival_lat,
        arr.longitude AS arrival_lon,
        f.est_departure_airport_horiz_distance,
        f.est_arrival_airport_horiz_distance
    FROM DATAEXPERT_STUDENT.HITESH.stg_opensky_flights f
    LEFT JOIN DATAEXPERT_STUDENT.HITESH.stg_opensky_airports dep
        ON f.est_departure_airport = dep.icao
    LEFT JOIN DATAEXPERT_STUDENT.HITESH.stg_opensky_airports arr
        ON f.est_arrival_airport = arr.icao
),

route_metrics AS (
    SELECT
        *,
        ROUND(flight_duration_seconds / 60.0, 1) AS flight_duration_minutes,
        ROUND(flight_duration_seconds / 3600.0, 2) AS flight_duration_hours,
        CONCAT(COALESCE(est_departure_airport, 'UNK'), ' → ', COALESCE(est_arrival_airport, 'UNK')) AS route,
        -- Great-circle distance approximation (Haversine, in km)
        CASE
            WHEN departure_lat IS NOT NULL AND arrival_lat IS NOT NULL THEN
                ROUND(
                    2 * 6371 * ASIN(SQRT(
                        POWER(SIN(RADIANS(arrival_lat - departure_lat) / 2), 2) +
                        COS(RADIANS(departure_lat)) * COS(RADIANS(arrival_lat)) *
                        POWER(SIN(RADIANS(arrival_lon - departure_lon) / 2), 2)
                    )), 1)
            ELSE NULL
        END AS estimated_distance_km
    FROM flights_with_airports
)

SELECT * FROM route_metrics
  );

