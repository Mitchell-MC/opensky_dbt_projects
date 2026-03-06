{% test valid_position_source(model, column_name) %}
with validation as (
    select
        {{ column_name }} as position_source_value
    from {{ model }}
    where {{ column_name }} is not null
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
{% endtest %}
