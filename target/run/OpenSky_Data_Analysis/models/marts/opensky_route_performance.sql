
  create or replace   view DATAEXPERT_STUDENT.HITESH.opensky_route_performance
  
   as (
    -- opensky_route_performance.sql
-- Aggregates route-level statistics across all flights on the same route pair.

WITH route_stats AS (
    SELECT
        route,
        est_departure_airport,
        departure_airport_name,
        departure_city,
        departure_country,
        est_arrival_airport,
        arrival_airport_name,
        arrival_city,
        arrival_country,
        COUNT(*) AS total_flights,
        COUNT(DISTINCT icao24) AS unique_aircraft,
        AVG(flight_duration_minutes) AS avg_duration_minutes,
        MIN(flight_duration_minutes) AS min_duration_minutes,
        MAX(flight_duration_minutes) AS max_duration_minutes,
        STDDEV(flight_duration_minutes) AS stddev_duration_minutes,
        AVG(estimated_distance_km) AS avg_distance_km,
        MIN(departure_time) AS earliest_flight,
        MAX(departure_time) AS latest_flight
    FROM DATAEXPERT_STUDENT.HITESH.int_flight_routes
    WHERE est_departure_airport IS NOT NULL
      AND est_arrival_airport IS NOT NULL
    GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9
)

SELECT
    *,
    CASE
        WHEN total_flights >= 20 THEN 'High Frequency'
        WHEN total_flights >= 5 THEN 'Medium Frequency'
        ELSE 'Low Frequency'
    END AS route_frequency_tier,
    CASE
        WHEN avg_distance_km IS NOT NULL AND avg_duration_minutes > 0 THEN
            ROUND(avg_distance_km / (avg_duration_minutes / 60.0), 1)
        ELSE NULL
    END AS avg_ground_speed_kmh,
    CASE
        WHEN departure_country = arrival_country THEN 'Domestic'
        ELSE 'International'
    END AS route_type,
    DENSE_RANK() OVER (ORDER BY total_flights DESC) AS route_popularity_rank
FROM route_stats
  );

