create or replace function bl_cl.fnc_get_new_subcategories()
returns table(
    subcategory_src_id varchar,
    subcategory_name varchar,
    category_src_id varchar,
    source_system varchar,
    source_entity varchar
)
language plpgsql
as $$
begin

    return query

    select distinct
        src.subcategory_name::varchar as subcategory_src_id,
        src.subcategory_name::varchar as subcategory_name,

        case
            when src.subcategory_name in
            ('Accessories',
             'Desk Organization',
             'Paper Products',
             'Writing Instruments')
                then 'OFFICE_SUPPLIES'

            when src.subcategory_name in
            ('Coffee',
             'Teas',
             'Beverage Containers')
                then 'BEVERAGES'

            when src.subcategory_name in
            ('Peripherals',
             'Storage')
                then 'TECHNOLOGY'

            else 'n.a.'
        end::varchar as category_src_id,

        'sa_online'::varchar as source_system,
        'src_online_sales'::varchar as source_entity

    from sa_online_sales.src_online_sales src
    where src.subcategory_name is not null;

end;
$$;
