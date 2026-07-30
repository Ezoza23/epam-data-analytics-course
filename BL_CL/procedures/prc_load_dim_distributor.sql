create or replace procedure bl_cl.prc_load_dim_distributor()
language plpgsql
as $$
declare
v_rows_affected int := 0;
begin

update bl_dm.dim_distributor d
set end_dt = current_date - 1,
is_active = false,
update_dt = current_date
from bl_3nf.ce_distributors s
where d.distributor_src_id = s.distributor_src_id
and d.source_system = s.source_system
and d.is_active = true
and (
coalesce(d.distributor_name,'n.a.') <> coalesce(s.distributor_name,'n.a.')
or
coalesce(d.distributor_tier,'n.a.') <> coalesce(s.distributor_tier,'n.a.')
);

insert into bl_dm.dim_distributor
(
distributor_surr_id,
distributor_src_id,
distributor_name,
distributor_tier,
start_dt,
end_dt,
is_active,
insert_dt,
update_dt,
source_entity,
source_system
)
select
nextval('bl_dm.seq_dim_distributor'),
s.distributor_src_id,
s.distributor_name,
s.distributor_tier,
current_date,
'9999-12-31',
true,
current_date,
current_date,
s.source_entity,
s.source_system
from bl_3nf.ce_distributors s
where not exists
(
select 1
from bl_dm.dim_distributor d
where d.distributor_src_id = s.distributor_src_id
and d.source_system = s.source_system
and d.is_active = true
and coalesce(d.distributor_name,'n.a.') = coalesce(s.distributor_name,'n.a.')
and coalesce(d.distributor_tier,'n.a.') = coalesce(s.distributor_tier,'n.a.')
);

get diagnostics v_rows_affected = row_count;

insert into bl_cl.log_table
(proc_name, rows_affected, log_msg)
values
(
'prc_load_dim_distributor',
v_rows_affected,
'loading completed successfully'
);

exception
when others then

insert into bl_cl.log_table
(proc_name, rows_affected, log_msg)
values
(
'prc_load_dim_distributor',
0,
'error: ' || sqlerrm
);

end;
$$;