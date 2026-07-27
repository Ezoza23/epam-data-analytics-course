create or replace procedure bl_cl.prc_load_ce_categories()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_categories (
category_id,
category_src_id,
category_name,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_categories'),
src.category_src_id,
src.category_name,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_categories() src
where not exists (
select 1
from bl_3nf.ce_categories tgt
where tgt.category_src_id = src.category_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_categories', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_categories', 0, 'error: ' || sqlerrm);
end;
$$;
