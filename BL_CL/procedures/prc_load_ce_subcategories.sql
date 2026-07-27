create or replace procedure bl_cl.prc_load_ce_subcategories()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_subcategories (
subcategory_id,
subcategory_src_id,
subcategory_name,
category_id,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_subcategories'),
src.subcategory_src_id,
src.subcategory_name,
coalesce(cat.category_id, -1),
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_subcategories() src
left join bl_3nf.ce_categories cat
on cat.category_src_id = src.category_src_id
and cat.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_subcategories tgt
where tgt.subcategory_src_id = src.subcategory_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_subcategories', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_subcategories', 0, 'error: ' || sqlerrm);
end;
$$;
