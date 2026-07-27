create or replace function bl_cl.fnc_get_new_economic_regions()
returns table(
econ_reg_src_id varchar,
econ_reg_name varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.economic_region, 'n.a.') as econ_reg_src_id,
coalesce(src.economic_region, 'n.a.') as econ_reg_name,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.economic_region is not null;
end;
$$ language plpgsql;
