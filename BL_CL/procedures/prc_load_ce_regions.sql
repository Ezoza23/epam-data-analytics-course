create or replace procedure bl_cl.prc_load_ce_regions()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_regions (
region_id,
region_src_id,
region_name,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_regions'),
src.region_src_id,
src.region_name,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select distinct
coalesce(location_region, 'n.a.') as region_src_id,
coalesce(location_region, 'n.a.') as region_name,
'sa_offline' as source_system,
'src_offline_sales' as source_entity
from sa_offline_sales.src_offline_sales
where location_region is not null
union all
select distinct
coalesce(management_region, 'n.a.') as region_src_id,
coalesce(management_region, 'n.a.') as region_name,
'sa_online' as source_system,
'src_online_sales' as source_entity
from sa_online_sales.src_online_sales
where management_region is not null) src
where not exists (
select 1
from bl_3nf.ce_regions tgt
where tgt.region_src_id = src.region_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_regions', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_regions', 0, 'error: ' || sqlerrm);
end;
$$;
