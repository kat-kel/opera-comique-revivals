-- Grain: one row per expression. The register knows one expression per work.
-- version_id = title + a sequence within that title, in order of creation date (charlton_id
-- breaks ties). The sequence only goes past 1 where several works share a title.

select
    format('{}-{}', title, row_number() over (partition by title order by creation_date, charlton_id)) as version_id,
    charlton_id,
    title,
    creation_date,
    n_acts,
    has_ballet,
    has_borrowed_music
from {{ ref('int_works') }}
