{% test valid_category(model, column_name) %}
with validation as (
    select
        {{ column_name }} as category_value
    from {{ model }}
    where {{ column_name }} is not null
),
validation_errors as (
    select
        category_value
    from validation
    -- OpenSky aircraft category codes:
    --   0 = No info, 1 = No ADS-B emitter category info
    --   2 = Light (<15500 lbs), 3 = Small (15500-75000 lbs)
    --   4 = Large (75000-300000 lbs), 5 = High Vortex Large
    --   6 = Heavy (>300000 lbs), 7 = High Performance (>5g, >400kts)
    --   8 = Rotorcraft, 9-12 = Glider/Balloon/Skydiver/Ultralight
    --   13 = Reserved, 14 = UAV, 15 = Space Vehicle
    --   16 = Surface Emergency, 17 = Surface Service, 18-19 = Obstruction
    where category_value < 0 or category_value > 19
)
select *
from validation_errors
{% endtest %}
