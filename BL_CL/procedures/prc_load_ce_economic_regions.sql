create or replace procedure bl_cl.prc_load_ce_economic_regions()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_economic_regions (
economic_region_id,
economic_region_src_id,
economic_region_name,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_economic_regions'),
src.econ_reg_src_id,
src.econ_reg_name,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_economic_regions() src
where not exists (
select 1
from bl_3nf.ce_economic_regions tgt
where tgt.economic_region_src_id = src.econ_reg_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_economic_regions', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_economic_regions', 0, 'error: ' || sqlerrm);
end;
$$;
