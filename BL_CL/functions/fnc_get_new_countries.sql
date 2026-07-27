create or replace function bl_cl.fnc_get_new_countries()
returns table(
country_src_id varchar,
country_name varchar,
region_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.country, 'n.a.') as country_src_id,
coalesce(src.country, 'n.a.') as country_name,
coalesce(src.management_region, 'n.a.') as region_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.country is not null
union all
select distinct
coalesce(src.distributor_country, 'n.a.') as country_src_id,
coalesce(src.distributor_country, 'n.a.') as country_name,
'n.a.' as region_src_id,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.distributor_country is not null;
end;
$$ language plpgsql;
