create or replace function bl_cl.fnc_get_new_cities()
returns table(
city_src_id varchar,
city_name varchar,
country_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.city, 'n.a.') as city_src_id,
coalesce(src.city, 'n.a.') as city_name,
coalesce(src.country, 'n.a.') as country_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.city is not null
union all
select distinct
coalesce(src.distributor_city, 'n.a.') as city_src_id,
coalesce(src.distributor_city, 'n.a.') as city_name,
coalesce(src.distributor_country, 'n.a.') as country_src_id,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.distributor_city is not null;
end;
$$ language plpgsql;
