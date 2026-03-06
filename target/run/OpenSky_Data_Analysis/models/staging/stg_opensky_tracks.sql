
  create or replace   view DATAEXPERT_STUDENT.HITESH.stg_opensky_tracks
  
   as (
    SELECT
    icao24,
    TRIM(callsign) AS callsign,
    start_time,
    end_time,
    track_timestamp,
    latitude,
    longitude,
    baro_altitude,
    true_track,
    on_ground,
    TO_TIMESTAMP_NTZ(start_time) AS track_start_timestamp,
    TO_TIMESTAMP_NTZ(end_time) AS track_end_timestamp,
    TO_TIMESTAMP_NTZ(track_timestamp) AS waypoint_timestamp
FROM DATAEXPERT_STUDENT.HITESH.OPENSKY_TRACKS
  );

