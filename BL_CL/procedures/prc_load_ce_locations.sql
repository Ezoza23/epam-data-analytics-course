create or replace procedure bl_cl.prc_load_ce_locations()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_locations (
location_id,
location_src_id,
street_address,
postal_code,
city_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_locations'),
src.location_src_id,
src.street_address,
src.postal_code,
coalesce(ci.city_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_locations() src
left join bl_3nf.ce_cities ci
on ci.city_src_id = src.city_src_id
and ci.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_locations tgt
where tgt.location_src_id = src.location_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_locations', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_locations', 0, 'error: ' || sqlerrm);
end;
$$;
