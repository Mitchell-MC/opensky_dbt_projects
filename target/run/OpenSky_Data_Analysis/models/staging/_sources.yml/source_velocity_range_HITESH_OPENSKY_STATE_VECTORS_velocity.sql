select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
with validation as (
    select
        velocity as velocity_value
    from DATAEXPERT_STUDENT.HITESH.OPENSKY_STATE_VECTORS
    where velocity is not null
),
validation_errors as (
    select
        velocity_value
    from validation
    -- Velocity in m/s: 0 to ~340 m/s (Mach 1 ≈ 343 m/s; most aircraft are subsonic)
    where velocity_value < 0 or velocity_value > 400
)
select *
from validation_errors

      
    ) dbt_internal_test