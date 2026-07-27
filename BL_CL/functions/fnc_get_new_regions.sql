create or replace function bl_cl.fnc_get_new_regions()
returns table(
region_src_id varchar,
region_name varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.management_region, 'n.a.') as region_src_id,
coalesce(src.management_region, 'n.a.') as region_name,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.management_region is not null;
end;
$$ language plpgsql;
