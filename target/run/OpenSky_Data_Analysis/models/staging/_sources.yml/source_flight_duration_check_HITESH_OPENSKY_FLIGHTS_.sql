select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
-- Table-level test: flags flights where duration is negative or
-- unreasonably long (> 24 hours = 86400 seconds).

with flight_durations as (
    select
        icao24,
        first_seen,
        last_seen,
        last_seen - first_seen as duration_seconds
    from DATAEXPERT_STUDENT.HITESH.OPENSKY_FLIGHTS
    where first_seen is not null
      and last_seen is not null
),

validation_errors as (
    select *
    from flight_durations
    where duration_seconds < 0
       or duration_seconds > 86400
)

select *
from validation_errors

      
    ) dbt_internal_test