create or replace procedure bl_cl.prc_load_ce_stores()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_stores (
store_id,
store_src_id,
store_name,
location_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_stores'),
src.store_src_id,
src.store_name,
coalesce(l.location_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_stores() src
left join bl_3nf.ce_locations l
on l.location_src_id = src.location_src_id
and l.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_stores tgt
where tgt.store_src_id = src.store_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_stores', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_stores', 0, 'error: ' || sqlerrm);
end;
$$;
