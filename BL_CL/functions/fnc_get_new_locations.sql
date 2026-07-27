create or replace function bl_cl.fnc_get_new_locations()
returns table(
location_src_id varchar,
street_address varchar,
postal_code varchar,
city_src_id varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.location_id, 'n.a.') as location_src_id,
'n.a.' as street_address,
'n.a.' as postal_code,
coalesce(src.city, 'n.a.') as city_src_id,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.location_id is not null
union all
select distinct
coalesce(src.location_id, 'n.a.') as location_src_id,
coalesce(src.location_street, 'n.a.') as street_address,
coalesce(src.location_postal_code, 'n.a.') as postal_code,
coalesce(src.location_city, 'n.a.') as city_src_id,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales src
where src.location_id is not null;
end;
$$ language plpgsql;
