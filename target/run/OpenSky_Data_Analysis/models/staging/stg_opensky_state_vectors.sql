
  create or replace   view DATAEXPERT_STUDENT.HITESH.stg_opensky_state_vectors
  
   as (
    SELECT
    icao24,
    TRIM(callsign) AS callsign,
    origin_country,
    time_position,
    last_contact,
    longitude,
    latitude,
    baro_altitude,
    on_ground,
    velocity,
    true_track,
    vertical_rate,
    sensors,
    geo_altitude,
    squawk,
    spi,
    position_source,
    category,
    snapshot_time,
    TO_TIMESTAMP_NTZ(snapshot_time) AS snapshot_timestamp
FROM DATAEXPERT_STUDENT.HITESH.OPENSKY_STATE_VECTORS
  );

