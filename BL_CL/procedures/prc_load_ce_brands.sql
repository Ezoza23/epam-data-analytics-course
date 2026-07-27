create or replace procedure bl_cl.prc_load_ce_brands()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_brands (
brand_id,
brand_src_id,
brand_name,
brand_tier,
source_system,
source_entity,
insert_dt,
update_dt)
select distinct
nextval('bl_3nf.seq_ce_brands'),
src.brand_src_id,
src.brand_name,
coalesce(src.brand_tier, 'n/a') as brand_tier,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select
brand_id as brand_src_id,
brand_name,
'n/a' as brand_tier,
'SA_OFFLINE_SALES' as source_system,
'SRC_OFFLINE_SALES' as source_entity
from sa_offline_sales.src_offline_sales
where brand_id is not null
union all
select
brand_id as brand_src_id,
brand_name,
'n/a' as brand_tier,
'SA_ONLINE_SALES' as source_system,
'SRC_ONLINE_SALES' as source_entity
from sa_online_sales.src_online_sales
where brand_id is not null) src
where not exists (
select 1
from bl_3nf.ce_brands tgt
where tgt.brand_src_id = src.brand_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_brands', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_brands', 0, 'error: ' || sqlerrm);
end;
$$;