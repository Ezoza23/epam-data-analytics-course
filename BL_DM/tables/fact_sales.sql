drop table if exists bl_dm.fact_sales cascade;

drop sequence if exists bl_dm.seq_fact_sales;

create sequence bl_dm.seq_fact_sales
start with 1;

create table bl_dm.fact_sales(
sales_surr_id bigint primary key,
customer_surr_id bigint,
product_surr_id bigint,
distributor_surr_id bigint,
location_surr_id bigint,
store_surr_id bigint,
date_surr_id bigint,
quantity int,
unit_price numeric,
total_amount numeric,
source_system varchar,
source_entity varchar,
insert_dt date,
update_dt date
);

insert into bl_dm.fact_sales values
(-1,-1,-1,-1,-1,-1,-1,0,0,0,'n.a.','n.a.',current_date,current_date);