-- setup schemas
create schema if not exists bl_3nf;
create schema if not exists bl_cl;
create schema if not exists bl_dm;

-- 1. sequences setup (strictly using sequences, no serial types)
drop sequence if exists bl_dm.seq_dim_distributors_surr_id cascade;
create sequence bl_dm.seq_dim_distributors_surr_id start with 1 increment by 1;

drop sequence if exists bl_dm.seq_dim_products_scd_surr_id cascade;
create sequence bl_dm.seq_dim_products_scd_surr_id start with 1 increment by 1;

-- 2. target dimensional model tables (bl_dm)

-- scd type 1 dimension: dim_distributors
drop table if exists bl_dm.dim_distributors cascade;
create table bl_dm.dim_distributors (
distributor_surr_id bigint not null primary key,
distributor_src_id varchar(100) not null,
distributor_name varchar(255) not null,
distributor_tier varchar(50) not null,
source_system varchar(100) not null,
source_entity varchar(100) not null,
insert_dt date not null,
update_dt date not null);
ALTER TABLE bl_dm.dim_distributors 
ADD CONSTRAINT uk_dim_distributors_src_id UNIQUE (distributor_src_id);
-- scd type 2 dimension: dim_products_scd
drop table if exists bl_dm.dim_products_scd cascade;
create table bl_dm.dim_products_scd (
product_surr_id bigint not null primary key,
product_src_id varchar(100) not null,
product_name varchar(255) not null,
brand_id bigint not null,
start_dt date not null,
end_dt date not null,
is_active varchar(1) not null,
source_system varchar(100) not null,
source_entity varchar(100) not null,
insert_dt date not null);

-- insert mandatory default -1 ("n.a.") rows
insert into bl_dm.dim_distributors (
distributor_surr_id, distributor_src_id, distributor_name, distributor_tier, source_system, source_entity, insert_dt, update_dt)
values (-1, '-1', 'n.a.', 'n.a.', 'MANUAL', 'MANUAL', '1990-01-01', '1990-01-01')
on conflict (distributor_surr_id) do nothing;

insert into bl_dm.dim_products_scd (
product_surr_id, product_src_id, product_name, brand_id, start_dt, end_dt, is_active, source_system, source_entity, insert_dt)
values (-1, '-1', 'n.a.', -1, '1990-01-01', '9999-12-31', 'Y', 'MANUAL', 'MANUAL', '1990-01-01')
on conflict (product_surr_id) do nothing;


-- 3. composite types & logging setup
drop type if exists bl_cl.t_distributor_rec cascade;
create type bl_cl.t_distributor_rec as (
d_id varchar(100),
d_name varchar(255),
d_tier varchar(50));

drop table if exists bl_cl.log_table cascade;
create table bl_cl.log_table (
log_id bigint generated always as identity primary key,
log_dt timestamp default now(),
proc_name varchar(100),
rows_affected int,
log_msg text);

create or replace procedure bl_cl.prc_write_log(
p_proc_name varchar,
p_rows_affected int,
p_msg text)
language plpgsql
as $_procedure_$
begin
insert into bl_cl.log_table(proc_name, rows_affected, log_msg)
values (p_proc_name, p_rows_affected, p_msg);
end;
$_procedure_$;

-- 4. dimension loading procedures

-- procedure 1: load dim_distributors
create or replace procedure bl_cl.prc_load_dim_distributors()
language plpgsql
as $_procedure_$
declare
cur_distributors refcursor;
v_rec bl_cl.t_distributor_rec;
v_query text;
v_rows int := 0;
v_affected int := 0;
begin
v_query := 'select distributor_id::varchar, distributor_name, distributor_tier from bl_3nf.ce_distributors';

open cur_distributors for execute v_query;
loop
fetch cur_distributors into v_rec;
exit when not found;

insert into bl_dm.dim_distributors (
distributor_surr_id,
distributor_src_id,
distributor_name,
distributor_tier,
source_system,
source_entity,
insert_dt,
update_dt)
values (
nextval('bl_dm.seq_dim_distributors_surr_id'),
v_rec.d_id,
v_rec.d_name,
v_rec.d_tier,
'BL_3NF',
'CE_DISTRIBUTORS',
current_date,
current_date)
on conflict (distributor_src_id) do update set
distributor_name = excluded.distributor_name,
distributor_tier = excluded.distributor_tier,
update_dt = current_date
where 
bl_dm.dim_distributors.distributor_name <> excluded.distributor_name 
or bl_dm.dim_distributors.distributor_tier <> excluded.distributor_tier;

get diagnostics v_affected = row_count;
v_rows := v_rows + v_affected;

end loop;
close cur_distributors;

call bl_cl.prc_write_log('prc_load_dim_distributors', v_rows, 'loading completed successfully');
exception when others then
call bl_cl.prc_write_log('prc_load_dim_distributors', 0, 'error encountered: ' || sqlerrm);
end;
$_procedure_$;

-- procedure 2: load dim_products_scd
create or replace procedure bl_cl.prc_load_dim_products_scd()
language plpgsql
as $_procedure_$
declare
v_rec record;
v_rows int := 0;
begin
for v_rec in 
select product_id::varchar as p_src_id, product_name, brand_id 
from bl_3nf.ce_products loop

-- case A: active record exists with changed attributes -> expire and insert new version
if exists (
select 1 from bl_dm.dim_products_scd
where product_src_id = v_rec.p_src_id
and is_active = 'Y'
and (product_name <> v_rec.product_name or brand_id <> v_rec.brand_id)) then

update bl_dm.dim_products_scd
set end_dt = current_date,
is_active = 'N'
where product_src_id = v_rec.p_src_id
and is_active = 'Y';

insert into bl_dm.dim_products_scd (
product_surr_id,
product_src_id,
product_name,
brand_id,
start_dt,
end_dt,
is_active,
source_system,
source_entity,
insert_dt)
values (
nextval('bl_dm.seq_dim_products_scd_surr_id'),
v_rec.p_src_id,
v_rec.product_name,
v_rec.brand_id,
current_date,
'9999-12-31'::date,
'Y',
'BL_3NF',
'CE_PRODUCTS',
current_date);

v_rows := v_rows + 1;

-- brand new product -> insert initial active version
elsif not exists (
select 1 from bl_dm.dim_products_scd
where product_src_id = v_rec.p_src_id) then

insert into bl_dm.dim_products_scd (
product_surr_id,
product_src_id,
product_name,
brand_id,
start_dt,
end_dt,
is_active,
source_system,
source_entity,
insert_dt)
values (
nextval('bl_dm.seq_dim_products_scd_surr_id'),
v_rec.p_src_id,
v_rec.product_name,
v_rec.brand_id,
'1990-01-01'::date,
'9999-12-31'::date,
'Y',
'BL_3NF',
'CE_PRODUCTS',
current_date);

v_rows := v_rows + 1;
end if;

end loop;

call bl_cl.prc_write_log('prc_load_dim_products_scd', v_rows, 'scd2 loading completed successfully');
exception when others then
call bl_cl.prc_write_log('prc_load_dim_products_scd', 0, 'error encountered: ' || sqlerrm);
end;
$_procedure_$;

-- 5. authorization configuration
grant usage on schema bl_dm to bl_cl;
grant select, insert, update, delete on all tables in schema bl_dm to bl_cl;
grant usage, select on all sequences in schema bl_dm to bl_cl;


-- Testing
-- 1. insert/update distributor test record
insert into bl_3nf.ce_distributors (
distributor_id, distributor_src_id, distributor_name, distributor_tier, 
source_system, source_entity, insert_dt, update_dt)
values (
500, '500', 'apex distribution ltd', 'tier 1', 
'SA_OFFLINE', 'SRC_OFFLINE_SALES', current_date, current_date)
on conflict (distributor_id) do update set
distributor_name = excluded.distributor_name,
distributor_tier = excluded.distributor_tier,
update_dt = current_date;

-- 2. insert/update brand test record
insert into bl_3nf.ce_brands (
brand_id, brand_src_id, brand_name, brand_tier, 
source_system, source_entity, insert_dt, update_dt)
values (
10, '10', 'health boost nutrients', 'n/a', 
'SA_OFFLINE', 'SRC_OFFLINE_SALES', current_date, current_date)
on conflict (brand_id) do nothing;

-- 3. insert/update product test record
insert into bl_3nf.ce_products (
product_id, product_src_id, product_name, brand_id, 
source_system, source_entity, insert_dt, update_dt)
values (
800, '800', 'vitamin c 1000mg', 10, 
'SA_OFFLINE', 'SRC_OFFLINE_SALES', current_date, current_date)
on conflict (product_id) do update set
product_name = excluded.product_name,
update_dt = current_date;

-- 2. initial execution (run #1)
-- 1. Create the procedure
create or replace procedure bl_cl.prc_load_dim_distributors()
language plpgsql
as $_procedure_$
declare
cur_distributors refcursor;
v_rec bl_cl.t_distributor_rec;
v_query text;
v_rows int := 0;
v_affected int := 0;
begin
v_query := 'select distributor_id::varchar, distributor_name, distributor_tier from bl_3nf.ce_distributors';

open cur_distributors for execute v_query;
loop
fetch cur_distributors into v_rec;
exit when not found;

insert into bl_dm.dim_distributors (
distributor_surr_id,
distributor_src_id,
distributor_name,
distributor_tier,
source_system,
source_entity,
insert_dt,
update_dt)
values (
nextval('bl_dm.seq_dim_distributors_surr_id'),
v_rec.d_id,
v_rec.d_name,
v_rec.d_tier,
'BL_3NF',
'CE_DISTRIBUTORS',
current_date,
current_date)
on conflict (distributor_src_id) do update set
distributor_name = excluded.distributor_name,
distributor_tier = excluded.distributor_tier,
update_dt = current_date
where 
bl_dm.dim_distributors.distributor_name <> excluded.distributor_name 
or bl_dm.dim_distributors.distributor_tier <> excluded.distributor_tier;

get diagnostics v_affected = row_count;
v_rows := v_rows + v_affected;

end loop;
close cur_distributors;

call bl_cl.prc_write_log('prc_load_dim_distributors', v_rows, 'loading completed successfully');
exception when others then
call bl_cl.prc_write_log('prc_load_dim_distributors', 0, 'error encountered: ' || sqlerrm);
end;
$_procedure_$;

-- Grant permissions on schema and procedure
grant usage on schema bl_cl to public;
grant execute on procedure bl_cl.prc_load_dim_distributors() to public;

call bl_cl.prc_load_dim_distributors();
call bl_cl.prc_load_dim_products_scd();

-- initial run log (rows_affected > 0)
select * from bl_cl.log_table where proc_name in ('prc_load_dim_distributors', 'prc_load_dim_products_scd');

-- 3. repeatability test 
call bl_cl.prc_load_dim_distributors();
call bl_cl.prc_load_dim_products_scd();

-- idempotency proof (rows_affected = 0)
select * from bl_cl.log_table order by log_id desc limit 4;

-- target dimension records
SELECT * FROM bl_dm.dim_distributors ORDER BY distributor_surr_id ASC;
SELECT * FROM bl_dm.dim_products_scd ORDER BY product_surr_id ASC;
-- 4. scd type 2 verification
update bl_3nf.ce_products 
set product_name = 'vitamin c 1000mg extra strength', update_dt = current_date
where product_id = 800;

call bl_cl.prc_load_dim_products_scd();

-- updated scd2 rows showing historical versioning
select * from bl_dm.dim_products_scd order by product_src_id, start_dt;

-- view both version rows for Product 800
SELECT 
    product_surr_id,
    product_src_id,
    product_name,
    brand_id,
    start_dt,
    end_dt,
    is_active,
    source_system,
    source_entity,
    insert_dt
FROM bl_dm.dim_products_scd
WHERE product_src_id::text = '800'
ORDER BY start_dt ASC, product_surr_id ASC;