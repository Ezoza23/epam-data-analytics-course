-- Section 1: schema and sequences creation

create schema if not exists bl_dm;

commit;

create sequence if not exists bl_dm.seq_dim_stores_scd start with 1 increment by 1;
create sequence if not exists bl_dm.seq_dim_products start with 1 increment by 1;
create sequence if not exists bl_dm.seq_dim_customers start with 1 increment by 1;
create sequence if not exists bl_dm.seq_fct_sales_payments start with 1 increment by 1;

commit;

-- Section 2: dimension tables creation  (if not exists)

create table if not exists bl_dm.dim_dates (
date_id integer briefs primary key,
calendar_date date not null,
month_name varchar(20) not null,
day_name varchar(20) not null,
day_of_month integer not null,
is_weekend varchar(5) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null
);

create table if not exists bl_dm.dim_stores_scd (
store_surr_id bigint primary key default nextval('bl_dm.seq_dim_stores_scd'),
store_src_id varchar(50) not null,
store_name varchar(255) not null,
city_name varchar(100) not null,
country_name varchar(100) not null,
start_dt date not null,
end_dt date not null,
is_active varchar(5) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null
);

create table if not exists bl_dm.dim_products (
product_surr_id bigint primary key default nextval('bl_dm.seq_dim_products'),
product_src_id varchar(50) not null,
product_name varchar(255) not null,
subcategory_name varchar(100) not null,
category_name varchar(100) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null
);

create table if not exists bl_dm.dim_customers (
customer_surr_id bigint primary key default nextval('bl_dm.seq_dim_customers'),
customer_src_id varchar(50) not null,
first_name varchar(100) not null,
last_name varchar(100) not null,
email varchar(150) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null
);

commit;

-- Section 3: consolidated fact table creation 

create table if not exists bl_dm.fct_sales_payments (
fact_surr_id bigint primary key default nextval('bl_dm.seq_fct_sales_payments'),
date_id integer not null foreign key references bl_dm.dim_dates(date_id),
store_surr_id bigint not null foreign key references bl_dm.dim_stores_scd(store_surr_id),
product_surr_id bigint not null foreign key references bl_dm.dim_products(product_surr_id),
customer_surr_id bigint not null foreign key references bl_dm.dim_customers(customer_surr_id),
gross_amount numeric(10,2) null,
tax_amount numeric(10,2) null,
net_amount numeric(10,2) null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null
);

commit;

-- Section 4: default rows insertion (rerunnale via not exists) 

insert into bl_dm.dim_dates (date_id, calendar_date, month_name, day_name, day_of_month, is_weekend, source_system, source_entity, src_id)
select -1, '1900-01-01', 'na', 'na', -1, 'na', 'manual', 'manual', 'na'
where not exists (select 1 from bl_dm.dim_dates where date_id = -1);

insert into bl_dm.dim_stores_scd (store_surr_id, store_src_id, store_name, city_name, country_name, start_dt, end_dt, is_active, source_system, source_entity, src_id)
select -1, 'na', 'na', 'na', 'na', '1900-01-01', '9999-12-31', 'y', 'manual', 'manual', 'na'
where not exists (select 1 from bl_dm.dim_stores_scd where store_surr_id = -1);

insert into bl_dm.dim_products (product_surr_id, product_src_id, product_name, subcategory_name, category_name, source_system, source_entity, src_id)
select -1, 'na', 'na', 'na', 'na', 'manual', 'manual', 'na'
where not exists (select 1 from bl_dm.dim_products where product_surr_id = -1);

insert into bl_dm.dim_customers (customer_surr_id, customer_src_id, first_name, last_name, email, source_system, source_entity, src_id)
select -1, 'na', 'na', 'na', 'na', 'manual', 'manual', 'na'
where not exists (select 1 from bl_dm.dim_customers where customer_surr_id = -1);

commit;