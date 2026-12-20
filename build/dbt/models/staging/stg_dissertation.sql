-- The spreadsheet's dates are saved like "1820-01-01T00:00:00.000Z", but only the day matters.
-- We need to cut them down so that DuckDB doesn't read the timezone and potentially shift the date.
with spreadsheet_with_date_strings as (
    select
    * exclude (date_performance, date_creation),
    left(date_performance, 10) as performance_day,
    left(date_creation, 10) as creation_day
    from {{ source('dissertation', 'register') }}
)

select
    cast(performance_day as date) as performance_date,
    cast(id_charlton as varchar) as charlton_id,
    source,
    title,
    cast(creation_day as date) as creation_date,
    cast(acts as integer) as n_acts,

    -- Convert 'yes'/'no' to boolean
    is_ballet = 'yes' as has_ballet,
    is_borrowed = 'yes' as has_borrowed_music,

    -- Convert '0' to null
    nullif("Compositeur (1)", '0') as composer_1,
    nullif("Compositeur (2)", '0') as composer_2,
    nullif("Compositeur (3)", '0') as composer_3,
    nullif("Librettiste (1)", '0') as librettist_1,
    nullif("Librettiste (2)", '0') as librettist_2,
    nullif("Librettiste (3)", '0') as librettist_3,
    nullif("Librettiste (arr.) 1", '0') as librettist_arr_1,
    nullif("Librettiste (arr.) 2", '0') as librettist_arr_2,
    nullif("Librettiste (arr.) 3", '0') as librettist_arr_3
from spreadsheet_with_date_strings
