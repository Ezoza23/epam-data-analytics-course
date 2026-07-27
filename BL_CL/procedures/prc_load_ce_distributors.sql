create or replace procedure bl_cl.prc_load_ce_distributors()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_distributors (
distributor_id,
distributor_src_id,
distributor_name,
distributor_tier,
source_system,
source_entity,
insert_dt,
update_dt)
select distinct
src.distributor_src_id,
src.distributor_src_id,
src.distributor_name,
coalesce(src.distributor_tier, 'n/a') as distributor_tier,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select
distributor_id as distributor_src_id,
distributor_name,
'n/a' as distributor_tier,
'SA_OFFLINE_SALES' as source_system,
'SRC_OFFLINE_SALES' as source_entity
from sa_offline_sales.src_offline_sales
where distributor_id is not null
union all
select
distributor_id as distributor_src_id,
distributor_name,
'n/a' as distributor_tier,
'SA_ONLINE_SALES' as source_system,
'SRC_ONLINE_SALES' as source_entity
from sa_online_sales.src_online_sales
where distributor_id is not null) src
where not exists (
select 1
from bl_3nf.ce_distributors tgt
where tgt.distributor_src_id = src.distributor_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_distributors', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_distributors', 0, 'error: ' || sqlerrm);
end;
$$;