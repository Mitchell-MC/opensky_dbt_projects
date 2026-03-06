
  create or replace   view DATAEXPERT_STUDENT.HITESH.stg_opensky_departures
  
   as (
    WITH source AS (
    SELECT
        icao24,
        first_seen,
        est_departure_airport,
        last_seen,
        est_arrival_airport,
        TRIM(callsign) AS callsign,
        est_departure_airport_horiz_distance,
        est_departure_airport_vert_distance,
        est_arrival_airport_horiz_distance,
        est_arrival_airport_vert_distance,
        departure_airport_candidates_count,
        arrival_airport_candidates_count,
        queried_airport
    FROM DATAEXPERT_STUDENT.HITESH.OPENSKY_DEPARTURES
)
SELECT
    *,
    TO_TIMESTAMP_NTZ(first_seen) AS departure_time,
    TO_TIMESTAMP_NTZ(last_seen) AS arrival_time,
    last_seen - first_seen AS flight_duration_seconds
FROM source
  );

