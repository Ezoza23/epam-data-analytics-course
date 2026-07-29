create or replace procedure bl_cl.prc_load_dim_customer()
language plpgsql
as $$
declare
v_rows_affected int := 0;
begin

update bl_dm.dim_customer d
set end_dt = current_date - 1,
is_active = false,
update_dt = current_date
from bl_3nf.ce_customers s
where d.customer_src_id = s.customer_src_id
and d.source_system = s.source_system
and d.is_active = true
and (
coalesce(d.customer_name,'n.a.') <>
coalesce(s.first_name || ' ' || s.last_name,'n.a.')
or
coalesce(d.customer_email,'n.a.') <>
coalesce(s.email,'n.a.')
);

insert into bl_dm.dim_customer
(
customer_surr_id,
customer_src_id,
customer_name,
customer_email,
customer_phone,
start_dt,
end_dt,
is_active,
insert_dt,
update_dt,
source_entity,
source_system
)
select
nextval('bl_dm.seq_dim_customer'),
s.customer_src_id,
s.first_name || ' ' || s.last_name,
s.email,
'n.a.',
current_date,
'9999-12-31',
true,
current_date,
current_date,
s.source_entity,
s.source_system
from bl_3nf.ce_customers s
where not exists
(
select 1
from bl_dm.dim_customer d
where d.customer_src_id = s.customer_src_id
and d.source_system = s.source_system
and d.is_active = true
and coalesce(d.customer_name,'n.a.') =
coalesce(s.first_name || ' ' || s.last_name,'n.a.')
and coalesce(d.customer_email,'n.a.') =
coalesce(s.email,'n.a.')
);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table
(proc_name, rows_affected, log_msg)
values
(
'prc_load_dim_customer',
v_rows_affected,
'loading completed successfully'
);

exception
when others then

insert into bl_cl.log_table
(proc_name, rows_affected, log_msg)
values
(
'prc_load_dim_customer',
0,
'error: ' || sqlerrm
);

end;
$$;
