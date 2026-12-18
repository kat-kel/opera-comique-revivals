-- Grain: one row per expression performed on a day.

select
    expression.version_id,
    performances.performance_date
from {{ ref('int_performances') }} as performances
inner join {{ ref('mart_expression') }} as expression
    on performances.charlton_id = expression.charlton_id
