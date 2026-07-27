create or replace function bl_cl.fnc_get_new_products()
returns table(
product_src_id varchar,
product_name varchar,
brand_src_id varchar,
src_system varchar,
src_entity varchar) as '
begin
return query
with unified_src as (
select distinct 
coalesce(s.product_id, ''n.a.'') as p_src_id,
coalesce(s.product_name, ''n.a.'') as p_name,
coalesce(s.brand_id, ''n.a.'') as b_src_id,
''SA_OFFLINE_SALES''::varchar as s_sys,
''SRC_OFFLINE_SALES''::varchar as s_ent
from sa_offline_sales.src_offline_sales s
where s.product_id is not null
union all
select distinct 
coalesce(s.product_id, ''n.a.'') as p_src_id,
coalesce(s.product_name, ''n.a.'') as p_name,
coalesce(s.brand_id, ''n.a.'') as b_src_id,
''SA_ONLINE_SALES''::varchar as s_sys,
''SRC_ONLINE_SALES''::varchar as s_ent
from sa_online_sales.src_online_sales s
where s.product_id is not null)
select u.p_src_id, u.p_name, u.b_src_id, u.s_sys, u.s_ent
from unified_src u
left join bl_3nf.ce_products t 
on u.p_src_id = t.product_src_id 
and u.s_sys = t.source_system
where t.product_id is null 
or u.p_name <> t.product_name;
end;
' language plpgsql;
