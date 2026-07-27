create or replace function bl_cl.fnc_get_new_brands()
returns table(
brand_src_id varchar,
brand_name varchar,
brand_tier varchar,
src_system varchar,
src_entity varchar) as '
begin
return query
with unified_src as (
select distinct 
coalesce(s.brand_id, ''n.a.'') as b_src_id,
coalesce(s.brand_name, ''n.a.'') as b_name,
''n.a.''::varchar as b_tier,
''SA_OFFLINE_SALES''::varchar as s_sys,
''SRC_OFFLINE_SALES''::varchar as s_ent
from sa_offline_sales.src_offline_sales s
where s.brand_id is not null
union all
select distinct 
coalesce(s.brand_id, ''n.a.'') as b_src_id,
coalesce(s.brand_name, ''n.a.'') as b_name,
coalesce(s.brand_tier, ''n.a.'') as b_tier,
''SA_ONLINE_SALES''::varchar as s_sys,
''SRC_ONLINE_SALES''::varchar as s_ent
from sa_online_sales.src_online_sales s
where s.brand_id is not null)
select u.b_src_id, u.b_name, u.b_tier, u.s_sys, u.s_ent
from unified_src u
left join bl_3nf.ce_brands t 
on u.b_src_id = t.brand_src_id 
and u.s_sys = t.source_system
where t.brand_id is null 
or u.b_name <> t.brand_name 
or u.b_tier <> t.brand_tier;
end;
' language plpgsql;
