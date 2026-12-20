-- Every name in the contributor columns of the dissertation spreadsheet must have a
-- row in the contributors seed file, under the same value in the latter's label_fk.
-- The test fails when a name is missing from the seed file or if the label_fk was edited.

with contributor_columns as (
    select
        composer_1,
        composer_2,
        composer_3,
        librettist_1,
        librettist_2,
        librettist_3,
        librettist_arr_1,
        librettist_arr_2,
        librettist_arr_3
    from {{ ref('stg_dissertation') }}
),

dissertation_names as (
    -- Each column in the wide spreadsheet becomes a row
    unpivot contributor_columns
    on columns(*)
    into name source_column value credited_as
)

select distinct
    dissertation_names.credited_as
from dissertation_names

-- Make sure each name from the dissertation spreadsheet is in the contributors seed file.
left join {{ ref('contributors') }} as contributors
    on dissertation_names.credited_as = contributors.label_fk

-- Anti-join: keep spreadsheet names that have no match in the seed file.
-- Any row returned is a failure. A passing test returns 0 rows.
where contributors.label_fk is null
    -- But skip the 'Non' entries, which I used in 2022 to mean null.
    and not dissertation_names.credited_as = 'Non'
