-- Grain: one row per row of the register (21,591), nothing dropped.
-- Only renaming and casting happens here; deduplication is done in the int_ models.

select
    -- Dates are cut as text rather than cast from the UTC timestamp, so that they
    -- cannot shift by a day with the session time zone.
    cast(left(date_performance, 10) as date) as performance_date,
    cast(id_charlton as varchar) as charlton_id,
    source,
    title,
    cast(left(date_creation, 10) as date) as creation_date,
    cast(acts as integer) as n_acts,
    is_ballet = 'yes' as has_ballet,
    is_borrowed = 'yes' as has_borrowed_music,

    -- The register fills empty cells with 0.
    nullif("Compositeur (1)", '0') as composer_1,
    nullif("Compositeur (2)", '0') as composer_2,
    nullif("Compositeur (3)", '0') as composer_3,
    nullif("Librettiste (1)", '0') as librettist_1,
    nullif("Librettiste (2)", '0') as librettist_2,
    nullif("Librettiste (3)", '0') as librettist_3,
    nullif("Librettiste (arr.) 1", '0') as librettist_arr_1,
    nullif("Librettiste (arr.) 2", '0') as librettist_arr_2,
    nullif("Librettiste (arr.) 3", '0') as librettist_arr_3
from {{ source('dissertation', 'register') }}
