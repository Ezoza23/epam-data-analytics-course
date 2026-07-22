-- 1. DM Sequences & Partitioned Fact Table Setup
drop sequence if exists bl_dm.seq_fct_sales_surr_id cascade;
create sequence bl_dm.seq_fct_sales_surr_id start with 1 increment by 1;

drop table if exists bl_dm.fct_sales_dd cascade;

-- Parent partitioned table (partitioned by range on event_date)
create table bl_dm.fct_sales_dd (
    sales_surr_id bigint not null,
    event_date date not null,
    distributor_surr_id bigint not null,
    product_surr_id bigint not null,
    sales_amount numeric(12, 2) not null,
    sales_qty int not null,
    source_system varchar(100) not null,
    source_entity varchar(100) not null,
    insert_dt date not null,
    constraint pk_fct_sales_dd primary key (sales_surr_id, event_date)
) partition by range (event_date);

-- Pre-create partitions for rolling window (e.g., recent months)
create table bl_dm.fct_sales_p2026_05 partition of bl_dm.fct_sales_dd
    for values from ('2026-05-01') to ('2026-06-01');

create table bl_dm.fct_sales_p2026_06 partition of bl_dm.fct_sales_dd
    for values from ('2026-06-01') to ('2026-07-01');

create table bl_dm.fct_sales_p2026_07 partition of bl_dm.fct_sales_dd
    for values from ('2026-07-01') to ('2026-08-01');

create or replace procedure bl_cl.prc_load_dm_fct_sales(p_load_date date)
language plpgsql
as $$
declare
    v_start_dt date := date_trunc('month', p_load_date);
    v_end_dt date := date_trunc('month', p_load_date) + interval '1 month';
    v_rows_inserted integer := 0;
begin
    insert into bl_dm.fct_sales_dd (
        sales_surr_id,
        event_date,
        distributor_surr_id,
        product_surr_id,
        sales_amount,
        sales_qty,
        source_system,
        source_entity,
        insert_dt
    )
    with src_dedup as (
        -- Group source data to ensure single rows per transaction signature
        select 
            src.sales_date,
            coalesce(d.distributor_surr_id, -1) as distributor_surr_id,
            coalesce(p.product_surr_id, -1) as product_surr_id,
            src.amount as sales_amount,
            count(*) as sales_qty
        from bl_3nf.ce_sales src
        left join bl_dm.dim_distributors d 
            on src.store_id::varchar = d.distributor_src_id
        left join bl_dm.dim_products_scd p 
            on src.product_id::varchar = p.product_src_id
           and src.sales_date >= p.start_dt 
           and src.sales_date < p.end_dt
        where src.sales_date >= v_start_dt 
          and src.sales_date < v_end_dt
        group by 
            src.sales_date,
            coalesce(d.distributor_surr_id, -1),
            coalesce(p.product_surr_id, -1),
            src.amount
    )
    select 
        nextval('bl_dm.seq_fct_sales_surr_id'),
        s.sales_date,
        s.distributor_surr_id,
        s.product_surr_id,
        s.sales_amount,
        s.sales_qty,
        'BL_3NF',
        'CE_SALES',
        current_date
    from src_dedup s
    where not exists (
        select 1 
        from bl_dm.fct_sales_dd existing 
        where existing.event_date = s.sales_date
          and existing.distributor_surr_id = s.distributor_surr_id
          and existing.product_surr_id = s.product_surr_id
          and existing.sales_amount = s.sales_amount
    );

    get diagnostics v_rows_inserted = row_count;

    insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
    values ('prc_load_dm_fct_sales', v_rows_inserted, 'DM Fact partition load completed successfully.');

    commit;
end;
$$;

-- Initial Run
call bl_cl.prc_load_dm_fct_sales('2026-07-15'::date);

select sale_id, sales_date, store_id, product_id, amount, source_system 
from bl_3nf.ce_sales 
order by sales_date desc 
limit 10;

-- Call the procedure with a valid date in June 2026
call bl_cl.prc_load_dm_fct_sales('2026-06-15'::date);

-- Check the DM table again
select sales_surr_id, event_date, distributor_surr_id, product_surr_id, sales_amount, sales_qty, insert_dt 
from bl_dm.fct_sales_dd 
order by event_date desc 
limit 10;

call bl_cl.prc_load_dm_fct_sales('2026-06-15'::date);
select log_id, log_dt, proc_name, rows_affected, log_msg
from bl_cl.log_table 
where proc_name = 'prc_load_dm_fct_sales' 
order by log_id desc 
limit 2;

select event_date, distributor_surr_id, product_surr_id, count(*)
from bl_dm.fct_sales_dd
group by event_date, distributor_surr_id, product_surr_id
having count(*) > 1;

select 
(select count(distinct sale_id) from bl_3nf.ce_sales) as total_3nf_fact_keys,
(select count(distinct sales_surr_id) from bl_dm.fct_sales_dd) as loaded_dm_fact_keys;












