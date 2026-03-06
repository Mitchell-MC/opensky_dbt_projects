
  create or replace   view DATAEXPERT_STUDENT.HITESH.opensky_live_airspace_map
  
   as (
    -- opensky_live_airspace_map.sql
-- Powers the real-time Grafana airspace map dashboard.
-- One row per aircraft per snapshot with display-ready fields.

SELECT
    t.icao24,
    t.callsign,
    t.origin_country,
    t.snapshot_timestamp,
    t.latitude,
    t.longitude,
    ROUND(t.velocity_knots) AS speed_knots,
    ROUND(t.velocity_kmh) AS speed_kmh,
    ROUND(t.baro_altitude_ft) AS altitude_ft,
    t.vertical_phase,
    t.altitude_band,
    t.speed_category,
    t.true_track AS heading,
    t.on_ground,
    t.squawk,
    CONCAT(t.icao24,
           COALESCE(' (' || t.callsign || ')', ''),
           ' — ', t.origin_country) AS aircraft_label
FROM DATAEXPERT_STUDENT.HITESH.int_speed_altitude_telemetry t
  );

