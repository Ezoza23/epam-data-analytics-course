drop sequence if exists bl_dm.seq_fct_sales_surr_id cascade;
create sequence bl_dm.seq_fct_sales_surr_id start with 1 increment by 1;

drop table if exists bl_dm.fct_sales_dd cascade;

create table bl_dm.fct_sales_dd (
sales_surr_id bigint not null,
event_date date not null,
distributor_surr_id bigint not null,
product_surr_id bigint not null,
sales_amount numeric(12, 2),
sales_qty int,
source_system varchar(100) not null,
source_entity varchar(100) not null,
insert_dt date not null,
update_dt date not null,
constraint pk_fct_sales_dd primary key (sales_surr_id, event_date)) partition by range (event_date);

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
    v_start_dt date := date_trunc('month', p_load_date)::date;
    v_end_dt date := (date_trunc('month', p_load_date) + interval '1 month')::date;
    v_partition_name text := 'fct_sales_p' || to_char(v_start_dt, 'YYYY_MM');
    v_rows_inserted integer := 0;
    v_old_partition record;
begin
    -- A. Dynamic Partition Creation & Attachment for Target Month
    if not exists (
        select 1 
        from pg_class c 
        join pg_namespace n on n.oid = c.relnamespace 
        where n.nspname = 'bl_dm' and c.relname = v_partition_name
    ) then
        execute format(
            'create table bl_dm.%I partition of bl_dm.fct_sales_dd for values from (%L) to (%L)',
            v_partition_name, v_start_dt, v_end_dt
        );
    end if;

    -- B. Rolling Window Cleanup: Detach and Drop partitions older than 3 months
    for v_old_partition in 
        select c.relname as partition_name
        from pg_inherits i
        join pg_class c on c.oid = i.inhrelid
        join pg_namespace n on n.oid = c.relnamespace
        where i.inhparent = 'bl_dm.fct_sales_dd'::regclass
          and c.relname ~ '^fct_sales_p\d{4}_\d{2}$'
          and to_date(substring(c.relname from 'fct_sales_p(\d{4}_\d{2})'), 'YYYY_MM') < (date_trunc('month', p_load_date) - interval '3 months')::date
    loop
        execute format('alter table bl_dm.fct_sales_dd detach partition bl_dm.%I', v_old_partition.partition_name);
        execute format('drop table bl_dm.%I', v_old_partition.partition_name);
    end loop;

    -- C. Fact Data Ingestion with Deduplication & Surrogate Key Resolution
    insert into bl_dm.fct_sales_dd (
        sales_surr_id,
        event_date,
        distributor_surr_id,
        product_surr_id,
        sales_amount,
        sales_qty,
        source_system,
        source_entity,
        insert_dt,
        update_dt
    )
    with src_dedup as (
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
        current_date,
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

    -- D. Logging Successful Execution
    insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
    values ('prc_load_dm_fct_sales', v_rows_inserted, 'DM Fact partition load completed successfully.');

exception when others then
    -- E. Exception Handling Block
    insert into bl_cl.log_table (proc_name, rows_affected, log_msg)
    values ('prc_load_dm_fct_sales', 0, 'Error encountered: ' || sqlerrm);
    raise;
end;
$$;

-- Create 3NF sales table if it doesn't exist
drop table if exists bl_3nf.ce_sales cascade;

create table bl_3nf.ce_sales (
    sale_id bigint primary key,
    sales_date date not null,
    store_id varchar(255) not null,
    product_id bigint not null,
    amount numeric(12, 2) not null,
    source_system varchar(50) not null,
    source_entity varchar(50) not null,
    insert_dt date not null,
    update_dt date not null
);

-- Insert sample test data for June 2026
insert into bl_3nf.ce_sales (sale_id, sales_date, store_id, product_id, amount, source_system, source_entity, insert_dt, update_dt)
select 
    generate_series(1, 5000) as sale_id,
    '2026-06-15'::date + (random() * 5)::integer as sales_date,
    '-1' as store_id,
    800 as product_id,
    round((random() * 1000)::numeric, 2) as amount,
    'OFFLINE' as source_system,
    'SRC_OFFLINE' as source_entity,
    current_date as insert_dt,
    current_date as update_dt;
-- Initial Run for June 2026
call bl_cl.prc_load_dm_fct_sales('2026-06-15'::date);

-- Repeatability Test (Run twice to verify rows_affected = 0 on second run)
call bl_cl.prc_load_dm_fct_sales('2026-06-15'::date);

-- Check Log Table Output
select log_id, log_dt, proc_name, rows_affected, log_msg
from bl_cl.log_table 
where proc_name = 'prc_load_dm_fct_sales' 
order by log_id desc 
limit 2;

-- Check for Duplicate Entries (Should return empty rows)
select event_date, distributor_surr_id, product_surr_id, count(*)
from bl_dm.fct_sales_dd
group by event_date, distributor_surr_id, product_surr_id
having count(*) > 1;




select sale_id, sales_date, store_id, product_id, amount, source_system 
from bl_3nf.ce_sales 
order by sales_date desc 
limit 10;

call bl_cl.prc_load_dm_fct_sales('2026-06-15'::date);

select sales_surr_id, event_date, distributor_surr_id, product_surr_id, sales_amount, sales_qty, insert_dt 
from bl_dm.fct_sales_dd 
order by event_date desc 
limit 10;
call bl_cl.prc_load_dm_fct_sales('2026-06-15'::date);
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
