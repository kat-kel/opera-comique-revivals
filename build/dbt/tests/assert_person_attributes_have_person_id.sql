{{ config(severity='warn') }}

-- Warns about rows of the contributors seed where person details have been filled in but the
-- name isn't linked to a person (person_id) yet.

select contributor_id, label_fk
from {{ ref('contributors') }}
where person_id is null
    and coalesce(last_name, first_names, title, gender, date_of_birth, date_of_death,
                 bnf_ark, viaf_id, wikidata_id) is not null
