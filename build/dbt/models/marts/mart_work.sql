-- Grain: one row per work (Charlton ID).

select
    charlton_id,
    title
from {{ ref('int_works') }}
