{% test coordinate_range(model, column_name, min_value, max_value) %}
with validation as (
    select
        {{ column_name }} as coord_value
    from {{ model }}
    where {{ column_name }} is not null
),
validation_errors as (
    select
        coord_value
    from validation
    where coord_value < {{ min_value }} or coord_value > {{ max_value }}
)
select *
from validation_errors
{% endtest %}
