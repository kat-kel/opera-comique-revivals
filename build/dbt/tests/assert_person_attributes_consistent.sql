-- A person credited under several names has several rows in the contributors seed, each
-- with the person's attributes. Fails for any person whose rows disagree on an attribute
-- (an empty cell does not disagree).

select person_id
from {{ ref('contributors') }}
where person_id is not null
group by person_id
having count(distinct last_name) > 1
    or count(distinct first_names) > 1
    or count(distinct title) > 1
    or count(distinct gender) > 1
    or count(distinct date_of_birth) > 1
    or count(distinct date_of_death) > 1
    or count(distinct bnf_ark) > 1
    or count(distinct viaf_id) > 1
    or count(distinct wikidata_id) > 1
