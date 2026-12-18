-- Every name in the register's contributor columns must have a row in the contributors seed,
-- under the same label_fk. Fails for a name that is missing, or whose label_fk was edited.
-- 'Non' is not a name: it's what the register has for work 929's missing librettist.

with register_names as (
    unpivot {{ ref('stg_register') }}
    on composer_1, composer_2, composer_3, librettist_1, librettist_2, librettist_3
    into name source_column value credited_as
)

select distinct register_names.credited_as
from register_names
left join {{ ref('contributors') }} as contributors
    on register_names.credited_as = contributors.label_fk
where contributors.label_fk is null
    and register_names.credited_as != 'Non'
