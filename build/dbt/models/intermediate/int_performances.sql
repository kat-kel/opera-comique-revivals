-- Grain: one row per work performed on a given day. source is the register's citation.
-- Six rows of the register are exact repeats; select distinct drops them.

select distinct
    performance_date,
    charlton_id,
    source
from {{ ref('stg_dissertation') }}
