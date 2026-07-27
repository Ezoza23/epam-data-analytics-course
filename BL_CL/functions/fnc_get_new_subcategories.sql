create or replace function bl_cl.fnc_get_new_subcategories()
returns table(
subcategory_src_id varchar,
subcategory_name varchar,
category_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.subcategory_name, 'n.a.') as subcategory_src_id,
coalesce(src.subcategory_name, 'n.a.') as subcategory_name,
'n.a.' as category_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.subcategory_name is not null;
end;
$$ language plpgsql;
