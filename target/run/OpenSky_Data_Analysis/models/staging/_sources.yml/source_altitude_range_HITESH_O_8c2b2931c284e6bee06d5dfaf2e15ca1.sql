select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
with validation as (
    select
        baro_altitude as altitude_value
    from DATAEXPERT_STUDENT.HITESH.OPENSKY_STATE_VECTORS
    where baro_altitude is not null
),
validation_errors as (
    select
        altitude_value
    from validation
    -- Valid barometric altitude range: -500 m (Dead Sea depressions) to 15,240 m (~50,000 ft)
    where altitude_value < -500 or altitude_value > 15240
)
select *
from validation_errors

      
    ) dbt_internal_test