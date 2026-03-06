# OpenSky Data Analysis — dbt Project Summary

## Overview

This is a **dbt (data build tool) project** called `OpenSky_Data_Analysis` that transforms raw aviation data from the [OpenSky Network](https://opensky-network.org/) into analytics-ready tables. It follows the **staging → intermediate → marts** layered architecture and targets a **Snowflake** data warehouse.

The project appears to be part of a **DataExpert.io** student course/lab, running against a shared Snowflake account (`DATAEXPERT_STUDENT` database).

---

## Tech Stack

| Component | Details |
|---|---|
| **Transformation** | dbt Core (v1.x) |
| **Warehouse** | Snowflake (`aab46027.us-west-2`) |
| **Orchestration** | Astronomer Airflow (Astro Runtime 12.5.0 via Docker) |
| **dbt Packages** | `dbt_utils` 1.1.1, `dbt_expectations` 0.10.3, `codegen` 0.12.1 |

---

## Data Sources (6 raw tables)

All sourced from the `HITESH` schema in the `DATAEXPERT_STUDENT` Snowflake database:

| Source Table | Description |
|---|---|
| `OPENSKY_STATE_VECTORS` | Live aircraft snapshots — position, velocity, altitude |
| `OPENSKY_FLIGHTS` | Historical flight records with departure/arrival estimates |
| `OPENSKY_ARRIVALS` | Airport arrival records |
| `OPENSKY_DEPARTURES` | Airport departure records |
| `OPENSKY_TRACKS` | Trajectory waypoints for individual flights |
| `OPENSKY_AIRPORTS` | Reference table of monitored airports |

---

## Model Architecture

```mermaid
graph LR
    subgraph Sources
        SV[STATE_VECTORS]
        FL[FLIGHTS]
        AR[ARRIVALS]
        DE[DEPARTURES]
        TR[TRACKS]
        AP[AIRPORTS]
    end

    subgraph "Staging (views)"
        stg_sv[stg_opensky_state_vectors]
        stg_fl[stg_opensky_flights]
        stg_ar[stg_opensky_arrivals]
        stg_de[stg_opensky_departures]
        stg_tr[stg_opensky_tracks]
        stg_ap[stg_opensky_airports]
    end

    subgraph "Intermediate (tables)"
        int_aa[int_aircraft_activity]
        int_at[int_airport_traffic]
        int_ad[int_airspace_density]
        int_alt[int_altitude_profiles]
        int_fr[int_flight_routes]
        int_gva[int_ground_vs_airborne]
        int_sat[int_speed_altitude_telemetry]
    end

    subgraph "Marts (tables)"
        m_au[opensky_aircraft_utilization]
        m_al[opensky_airport_leaderboard]
        m_ah[opensky_airspace_heatmap]
        m_asa[opensky_altitude_speed_analysis]
        m_fs[opensky_flight_summary]
        m_lam[opensky_live_airspace_map]
        m_rp[opensky_route_performance]
    end

    SV --> stg_sv
    FL --> stg_fl
    AR --> stg_ar
    DE --> stg_de
    TR --> stg_tr
    AP --> stg_ap

    stg_fl --> int_aa
    stg_ar --> int_at
    stg_de --> int_at
    stg_ap --> int_at
    stg_sv --> int_ad
    stg_tr --> int_alt
    stg_fl --> int_fr
    stg_ap --> int_fr
    stg_sv --> int_gva
    stg_sv --> int_sat

    int_aa --> m_au
    int_at --> m_al
    int_ad --> m_ah
    int_alt --> m_asa
    int_fr --> m_fs
    int_sat --> m_lam
    int_fr --> m_rp
```

### Staging Layer (6 models — materialized as **views**)
Clean and lightly transform raw source data:
- **Callsign trimming** across all models
- **Epoch → timestamp conversion** (`TO_TIMESTAMP_NTZ`) for `first_seen`, `last_seen`, `snapshot_time`, etc.
- **Computed columns**: `flight_duration_seconds`, `departure_time`, `arrival_time`
- **Deduplication** of airport records via `SELECT DISTINCT`

### Intermediate Layer (7 models — materialized as **tables**)

| Model | Purpose |
|---|---|
| `int_aircraft_activity` | Daily flight counts, airports visited, and flight hours per aircraft (ICAO24) |
| `int_airport_traffic` | Daily arrivals + departures per airport via full outer join, enriched with airport names |
| `int_airspace_density` | Aircraft density in 5°×5° lat/lon grid cells per time snapshot |
| `int_altitude_profiles` | Waypoint-by-waypoint altitude/speed profiles with estimated flight phases (CLIMB/CRUISE/DESCENT) and vertical rates |
| `int_flight_routes` | Flights enriched with airport metadata + Haversine great-circle distance calculation |
| `int_ground_vs_airborne` | Ground vs. airborne breakdown by country per snapshot |
| `int_speed_altitude_telemetry` | Speed/altitude telemetry with unit conversions (m/s→knots/km/h, m→ft), altitude bands, vertical phase, and speed categories |

### Marts Layer (7 models — materialized as **tables**)

| Model | Purpose | Key Features |
|---|---|---|
| `opensky_aircraft_utilization` | Per-aircraft daily utilization | Flight hours, utilization %, usage tier (Heavy/Medium/Light) |
| `opensky_airport_leaderboard` | Airport rankings by daily traffic | `DENSE_RANK` by total movements, rank tiers (Top 5/10/20) |
| `opensky_airspace_heatmap` | Grid-cell density for map visualization | Density levels (Sparse → Very High), grid center coordinates |
| `opensky_altitude_speed_analysis` | Per-flight altitude/speed profile stats | Phase-based averages, estimated aircraft class (Jet/Turboprop/Light) |
| `opensky_flight_summary` | One row per completed flight | Route, distance, avg ground speed, haul category, domestic vs international |
| `opensky_live_airspace_map` | Real-time aircraft positions for Grafana | Display-ready labels, speed/altitude in knots/feet |
| `opensky_route_performance` | Route-pair aggregate statistics | Frequency tier, avg ground speed, popularity rank, std dev of duration |

---

## Custom Data Quality Tests (6 macros)

| Macro | What It Validates |
|---|---|
| `altitude_range` | Barometric altitude between -500 m and 15,240 m (~50,000 ft) |
| `coordinate_range` | Latitude/longitude within configurable min/max bounds |
| `flight_duration_check` | Flight duration is non-negative and ≤ 24 hours |
| `valid_category` | Aircraft category codes between 0–19 per the OpenSky ADS-B specification |
| `valid_position_source` | Position source is one of 0 (ADS-B), 1 (ASTERIX), 2 (MLAT), 3 (FLARM) |
| `velocity_range` | Velocity between 0 and 400 m/s (subsonic check) |

Tests are applied at the source level in [_sources.yml](file:///c:/Users/mccal/Downloads/Formula_1/opensky_dbt_project/models/staging/_sources.yml) with some configured as `severity: warn`.

---

## Key Observations

> [!TIP]
> **Well-structured project** — follows dbt best practices with a clean 3-layer architecture, source definitions, custom test macros, and aviation-domain-specific data quality checks.

> [!WARNING]
> **Hardcoded credentials** — [profiles.yml](file:///c:/Users/mccal/Downloads/Formula_1/opensky_dbt_project/profiles.yml) contains plaintext credentials (`DataExpert123!`). This is likely fine for a student lab environment but should be moved to environment variables or a secrets manager for production use.

> [!NOTE]
> **Airflow integration** — The Dockerfile pulls from Astronomer's Astro Runtime image, and the `airflow_settings.yaml` is present but not yet configured (empty connection/pool/variable templates). The project is set up for orchestrated dbt runs via Airflow but the DAGs are not included in this directory.
