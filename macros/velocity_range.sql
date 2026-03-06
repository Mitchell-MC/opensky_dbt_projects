{% test velocity_range(model, column_name) %}
with validation as (
    select
        {{ column_name }} as velocity_value
    from {{ model }}
    where {{ column_name }} is not null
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
{% endtest %}
