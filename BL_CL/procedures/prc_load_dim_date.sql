create or replace procedure bl_cl.prc_load_dim_date()
language plpgsql
as $$
declare
v_rows_affected int;
begin

insert into bl_dm.dim_date(
date_surr_id, full_date, day_num,
month_num, month_name, quarter,
year_num, insert_dt, update_dt)
select
nextval('bl_dm.seq_dim_date'),
src.full_date,
extract(day from src.full_date),
extract(month from src.full_date),
to_char(src.full_date, 'month'),
'Q' || extract(quarter from src.full_date),
extract(year from src.full_date),
current_date,
current_date
from (
select distinct
sale_date::date as full_date
from sa_online_sales.src_online_sales
where sale_date is not null

union

select distinct
transaction_date::date as full_date
from sa_offline_sales.src_offline_sales
where transaction_date is not null
) src
where not exists (
select 1
from bl_dm.dim_date tgt
where tgt.full_date = src.full_date
);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table(
proc_name,
rows_affected,
log_msg)
values(
'prc_load_dim_date',
v_rows_affected,
'loading completed successfully');

exception when others then

insert into bl_cl.log_table(
proc_name,
rows_affected,
log_msg)
values(
'prc_load_dim_date',
0,
'error: ' || sqlerrm);

end;
$$;

