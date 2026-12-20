-- Grain: one row per work (Charlton ID), with the attributes of its (currently single) expression.
-- The register repeats these on every performance; select distinct collapses them, and the
-- unique test on charlton_id fails if any work's rows ever disagree with each other.

select distinct
    charlton_id,
    title,
    creation_date,
    n_acts,
    has_ballet,
    has_borrowed_music
from {{ ref('stg_dissertation') }}
