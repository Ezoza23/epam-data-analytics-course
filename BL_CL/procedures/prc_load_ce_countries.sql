create or replace procedure bl_cl.prc_load_ce_countries()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_countries (
country_id,
country_src_id,
country_name,
region_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_countries'),
src.country_src_id,
src.country_name,
coalesce(r.region_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_countries() src
left join bl_3nf.ce_regions r
on r.region_src_id = src.region_src_id
and r.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_countries tgt
where tgt.country_src_id = src.country_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_countries', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_countries', 0, 'error: ' || sqlerrm);
end;
$$;
