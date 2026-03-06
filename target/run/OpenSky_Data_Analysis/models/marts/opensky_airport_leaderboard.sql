
  create or replace   view DATAEXPERT_STUDENT.HITESH.opensky_airport_leaderboard
  
   as (
    -- opensky_airport_leaderboard.sql
-- Ranks airports by daily traffic volume. Feeds the Airport Operations dashboard.

WITH ranked AS (
    SELECT
        at.airport_icao,
        at.airport_name,
        at.city,
        at.country,
        at.traffic_date,
        at.arrival_count,
        at.departure_count,
        at.total_movements,
        at.unique_arriving_aircraft,
        at.unique_departing_aircraft,
        at.avg_arrival_flight_duration,
        at.avg_departure_flight_duration,
        DENSE_RANK() OVER (
            PARTITION BY at.traffic_date
            ORDER BY at.total_movements DESC
        ) AS daily_rank
    FROM DATAEXPERT_STUDENT.HITESH.int_airport_traffic at
)

SELECT
    *,
    CASE
        WHEN daily_rank <= 5 THEN 'Top 5'
        WHEN daily_rank <= 10 THEN 'Top 10'
        WHEN daily_rank <= 20 THEN 'Top 20'
        ELSE 'Other'
    END AS rank_tier,
    ROUND(arrival_count * 100.0 / NULLIF(total_movements, 0), 1) AS pct_arrivals,
    ROUND(departure_count * 100.0 / NULLIF(total_movements, 0), 1) AS pct_departures
FROM ranked
ORDER BY traffic_date DESC, daily_rank ASC
  );

