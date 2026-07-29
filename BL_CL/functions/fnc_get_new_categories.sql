create or replace function bl_cl.fnc_get_new_categories()
returns table(
    category_src_id varchar,
    category_name varchar,
    source_system varchar,
    source_entity varchar
)
language plpgsql
as $$
begin

    return query

    select
        'OFFICE_SUPPLIES'::varchar,
        'Office Supplies'::varchar,
        'MANUAL'::varchar,
        'MANUAL'::varchar

    union all

    select
        'BEVERAGES'::varchar,
        'Beverages'::varchar,
        'MANUAL'::varchar,
        'MANUAL'::varchar

    union all

    select
        'TECHNOLOGY'::varchar,
        'Technology'::varchar,
        'MANUAL'::varchar,
        'MANUAL'::varchar;

end;
$$;