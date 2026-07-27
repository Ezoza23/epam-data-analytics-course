create or replace function bl_cl.fnc_get_new_stores()
returns table(
store_src_id varchar,
store_name varchar,
location_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.store_name, 'n.a.') as store_src_id,
coalesce(src.store_name, 'n.a.') as store_name,
coalesce(src.location_id, 'n.a.') as location_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.store_name is not null;
end;
$$ language plpgsql;
