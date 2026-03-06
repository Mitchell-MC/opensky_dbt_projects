# OpenSky Pipeline & Dashboard Setup Guide

This guide will walk you through setting up the OpenSky data pipeline from scratch, ingesting the live and historical data into Snowflake, running the dbt transformations, and ultimately visualizing the data.

---

## 1. Prerequisites

Before running the pipeline, ensure you have the following installed on your local machine:
- **Python 3.9+**
- **Git**
- **Docker Desktop** (optional, but required if you want to run Airflow locally)

You will also need:
- Your **Snowflake Account** credentials (used in the student lab).
- The `opensky_dbt_project` repository cloned to your machine.

---

## 2. Environment Setup

### Install Python Dependencies
The standalone pipeline script requires the Snowflake Snowpark library, dbt for Snowflake, and OpenSky API libraries.

Run the following in your terminal from the project root directory (`c:\Users\mccal\Downloads\Formula_1`):

```bash
pip install snowflake-snowpark-python dbt-snowflake requests pandas
```

### Configure Snowflake Credentials
The pipeline uses the settings in `opensky_dbt_project/profiles.yml`. By default, it uses the course credentials.

You need to set your target Snowflake schema. The project uses an environment variable for this.

**On Windows (PowerShell):**
```powershell
$env:DBT_SCHEMA="YOUR_FIRST_NAME"
$env:SNOWFLAKE_ACCOUNT="aab46027.us-west-2"
$env:SNOWFLAKE_USER="dataexpert_student"
$env:SNOWFLAKE_PASSWORD="DataExpert123!"
```
*(Replace `YOUR_FIRST_NAME` with your actual schema name, e.g., `HITESH` or `MITCHELL`)*

You can also edit `opensky_dbt_project/dbt.env` and source it if you are using a bash-compatible terminal.

---

## 3. Running the Pipeline

The project includes a unified standalone script (`run_opensky_pipeline.py`) that handles *both* the Python extraction/loading and the dbt transformations.

### Option A: Complete Run (Ingestion + dbt)
To ingest data from the OpenSky API into Snowflake and then automatically trigger the dbt models and tests:

```bash
python run_opensky_pipeline.py
```
*Note: By default, this runs for "yesterday's" date.*

### Option B: Run for a Specific Date
If you want to pull historical flight data for a specific day:

```bash
python run_opensky_pipeline.py --date 2026-02-15
```

### Option C: Run Only dbt (Skip Extraction)
If you've already loaded the raw data and just want to rebuild your dbt models (for example, if you modified a SQL query):

```bash
python run_opensky_pipeline.py --skip-etl
```

### What happens during a complete run?
1. **Airport Seeds:** Loads static airport definitions.
2. **State Vectors:** Fetches a live snapshot of all aircraft currently in the air.
3. **Flights:** Fetches historical flights in 2-hour chunks for the target date.
4. **Traffic:** Pulls arrival and departure records for monitored airports.
5. **Tracks:** Trajectory waypoints for up to 50 aircraft.
6. **dbt deps & run:** Installs dbt packages and builds all staging, intermediate, and marts tables.
7. **dbt test:** Runs the custom aviation coordinate and altitude macros to ensure data quality.

---

## 4. Viewing the Dashboards

Once the pipeline completes successfully, your Snowflake `marts` tables will be fully populated. The primary endpoint for visual analytics in this project architecture is a BI tool (like Grafana or Preset) connected directly to Snowflake.

### Grafana App / Dashboard
The tables specifically designed to power dashboards include:
- `opensky_live_airspace_map` (Real-time locations)
- `opensky_airspace_heatmap` (Density grids)
- `opensky_airport_leaderboard` (Top traffic airports)

**To connect your dashboard:**
1. Open your BI Tool (e.g., Grafana).
2. Add a new **Snowflake Data Source**.
3. Use the same credentials provided in Step 2.
4. Point the queries to `DATAEXPERT_STUDENT.<YOUR_SCHEMA>.OPENSKY_LIVE_AIRSPACE_MAP` (or whichever mart table you are visualizing).

---

## 5. (Optional) Running via Astronomer Airflow

If you prefer to run the pipeline on a schedule rather than manually via the Python script, the project is structured for Astronomer's Astro CLI.

1. Ensure Docker Desktop is running.
2. Install the Astro CLI: `winget install -e --id Astronomer.Astro` (Windows).
3. From the project root, start the Airflow environment:
   ```bash
   astro dev start
   ```
4. Navigate to `http://localhost:8080` in your browser.
5. Turn on the `opensky_dag` to schedule regular extractions and dbt transformations.
