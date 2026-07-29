create or replace procedure bl_cl.prc_load_fact_sales()
language plpgsql
as $$
declare
    v_rows_affected int := 0;
begin

insert into bl_dm.fact_sales(
    sales_surr_id,
    customer_surr_id,
    product_surr_id,
    distributor_surr_id,
    location_surr_id,
    store_surr_id,
    date_surr_id,
    quantity,
    unit_price,
    total_amount,
    source_system,
    source_entity,
    insert_dt,
    update_dt
)
select
    nextval('bl_dm.seq_fact_sales'),

    coalesce(c.customer_surr_id,-1),
    coalesce(p.product_surr_id,-1),
    coalesce(d.distributor_surr_id,-1),
    coalesce(l.location_surr_id,-1),
    coalesce(s.store_surr_id,-1),
    coalesce(dt.date_surr_id,-1),

    src.quantity,
    src.unit_price,
    src.gross_amount,

    src.source_system,
    src.source_entity,
    current_date,
    current_date

from sa_online_sales.src_online_sales src

left join bl_dm.dim_customer c
    on c.customer_src_id = src.customer_id::varchar
    and c.source_system = src.source_system
    and c.is_active = true

left join bl_dm.dim_product p
    on p.product_src_id = src.product_id::varchar
    and p.source_system = src.source_system
    and p.is_active = true

left join bl_dm.dim_distributor d
    on d.distributor_src_id = src.distributor_id::varchar
    and d.source_system = src.source_system
    and d.is_active = true

left join bl_dm.dim_location l
    on l.location_src_id = src.location_id::varchar
    and l.source_system = src.source_system
    and l.is_active = true

left join bl_dm.dim_store s
    on s.store_src_id = src.store_id::varchar
    and s.source_system = src.source_system
    and s.is_active = true

left join bl_dm.dim_date dt
    on dt.full_date = src.sale_date

where not exists(
    select 1
    from bl_dm.fact_sales f
    where f.source_system = src.source_system
    and f.source_entity = src.source_entity
    and f.sales_surr_id = src.sales_id
);


get diagnostics v_rows_affected = row_count;


insert into bl_cl.log_table(
    proc_name,
    rows_affected,
    log_msg
)
values(
    'prc_load_fact_sales',
    v_rows_affected,
    'loading completed successfully'
);


exception
when others then

insert into bl_cl.log_table(
    proc_name,
    rows_affected,
    log_msg
)
values(
    'prc_load_fact_sales',
    0,
    'error: ' || sqlerrm
);

end;
$$;


