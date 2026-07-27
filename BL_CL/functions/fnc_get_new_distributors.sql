create or replace function bl_cl.fnc_get_new_distributors()
returns table(
distributor_src_id varchar,
distributor_name varchar,
distributor_tier varchar,
src_system varchar,
src_entity varchar) as '
begin
return query
with unified_src as (
select distinct 
coalesce(s.distributor_id, ''n.a.'') as d_src_id,
coalesce(s.distributor_name, ''n.a.'') as d_name,
coalesce(s.distributor_tier, ''n.a.'') as d_tier,
''SA_OFFLINE_SALES''::varchar as s_sys,
''SRC_OFFLINE_SALES''::varchar as s_ent
from sa_offline_sales.src_offline_sales s
where s.distributor_id is not null
union all
select distinct 
coalesce(s.distributor_id, ''n.a.'') as d_src_id,
coalesce(s.distributor_name, ''n.a.'') as d_name,
''n.a.''::varchar as d_tier,
''SA_ONLINE_SALES''::varchar as s_sys,
''SRC_ONLINE_SALES''::varchar as s_ent
from sa_online_sales.src_online_sales s
where s.distributor_id is not null)
select u.d_src_id, u.d_name, u.d_tier, u.s_sys, u.s_ent
from unified_src u
left join bl_3nf.ce_distributors t 
on u.d_src_id = t.distributor_src_id 
and u.s_sys = t.source_system
where t.distributor_id is null 
or u.d_name <> t.distributor_name 
or u.d_tier <> t.distributor_tier;
end;
' language plpgsql;
