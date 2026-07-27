create or replace procedure bl_cl.prc_load_ce_products()
language plpgsql
as $$
declare
v_rows_affected int;
begin
insert into bl_3nf.ce_products (
product_id,
product_src_id,
product_name,
brand_id,
source_system,
source_entity,
insert_dt,
update_dt)
select distinct
nextval('bl_3nf.seq_ce_products'),
src.product_src_id,
src.product_name,
b.brand_id,
src.source_system,
src.source_entity,
current_timestamp,
current_timestamp
from (
select
product_id as product_src_id,
product_name,
brand_id as brand_src_id,
'SA_OFFLINE_SALES' as source_system,
'SRC_OFFLINE_SALES' as source_entity
from sa_offline_sales.src_offline_sales
where product_id is not null
union all
select
product_id as product_src_id,
product_name,
brand_id as brand_src_id,
'SA_ONLINE_SALES' as source_system,
'SRC_ONLINE_SALES' as source_entity
from sa_online_sales.src_online_sales
where product_id is not null) src
inner join bl_3nf.ce_brands b
on b.brand_src_id = src.brand_src_id
and b.source_system = src.source_system
where not exists (
select 1
from bl_3nf.ce_products tgt
where tgt.product_src_id = src.product_src_id
and tgt.source_system = src.source_system);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_products', v_rows_affected, 'loading completed successfully');

exception when others then
insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
values ('prc_load_ce_products', 0, 'error: ' || sqlerrm);
end;
$$;