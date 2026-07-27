create or replace function bl_cl.fnc_get_new_categories()
returns table(
category_src_id varchar,
category_name varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.category_id, 'n.a.') as category_src_id,
coalesce(src.category_name, 'n.a.') as category_name,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.category_id is not null;
end;
$$ language plpgsql;
