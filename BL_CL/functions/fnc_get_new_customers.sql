create or replace function bl_cl.fnc_get_new_customers()
returns table(
cust_src_id varchar,
first_name varchar,
last_name varchar,
email varchar,
source_system varchar,
source_entity varchar
) as $$
begin
return query
select distinct
coalesce(src.email, 'n.a.') as cust_src_id,
coalesce(src.first_name, 'n.a.') as first_name,
coalesce(src.last_name, 'n.a.') as last_name,
coalesce(src.email, 'n.a.') as email,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales src
where src.email is not null;
end;
$$ language plpgsql;
