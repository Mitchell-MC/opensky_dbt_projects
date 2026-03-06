select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
with validation as (
    select
        position_source as position_source_value
    from DATAEXPERT_STUDENT.HITESH.OPENSKY_STATE_VECTORS
    where position_source is not null
),
validation_errors as (
    select
        position_source_value
    from validation
    -- OpenSky position sources:
    --   0 = ADS-B
    --   1 = ASTERIX (radar)
    --   2 = MLAT (multilateration)
    --   3 = FLARM
    where position_source_value not in (0, 1, 2, 3)
)
select *
from validation_errors

      
    ) dbt_internal_test