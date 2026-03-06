
with validation as (
    select
        latitude as coord_value
    from DATAEXPERT_STUDENT.HITESH.OPENSKY_STATE_VECTORS
    where latitude is not null
),
validation_errors as (
    select
        coord_value
    from validation
    where coord_value < -90 or coord_value > 90
)
select *
from validation_errors
