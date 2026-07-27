create or replace procedure bl_cl.prc_load_ce_customers()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_customers (
customer_id,
customer_src_id,
first_name,
last_name,
email,
source_system,
source_entity,
insert_dt,
update_dt)
select
nextval('bl_3nf.seq_ce_customers'),
src.cust_src_id,
src.first_name,
src.last_name,
src.email,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from bl_cl.fnc_get_new_customers() src
where not exists (
select 1
from bl_3nf.ce_customers tgt
where tgt.customer_src_id = src.cust_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_customers', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_customers', 0, 'error: ' || sqlerrm);
end;
$$;
