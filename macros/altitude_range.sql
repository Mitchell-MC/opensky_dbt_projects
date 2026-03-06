{% test altitude_range(model, column_name) %}
with validation as (
    select
        {{ column_name }} as altitude_value
    from {{ model }}
    where {{ column_name }} is not null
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
{% endtest %}
