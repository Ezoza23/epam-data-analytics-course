create or replace procedure bl_cl.prc_load_ce_cities()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_cities (
city_id,
city_src_id,
city_name,
country_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_cities'),
src.city_src_id,
src.city_name,
coalesce(c.country_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_cities() src
left join bl_3nf.ce_countries c
on c.country_src_id = src.country_src_id
and c.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_cities tgt
where tgt.city_src_id = src.city_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_cities', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_cities', 0, 'error: ' || sqlerrm);
end;
$$;
