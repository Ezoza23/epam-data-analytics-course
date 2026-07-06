-- task 6 – business layer 3nf ddl/dml pipelines (resubmission)
-- description: core 3nf engine executing 12-table tracking architecture

create schema if not exists bl_3nf;

-- part 1: definitions and sequences (surrogate key engines)

create sequence if not exists bl_3nf.seq_economic_regions start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_regions start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_countries start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_cities start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_addresses start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_categories start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_products start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_employees start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_stores start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_customers start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_sales start with 1 increment by 1;
create sequence if not exists bl_3nf.seq_payments start with 1 increment by 1;

-- part 2: ddl structural schema generation (12 required tables from hw3)

-- table: bl_economic_regions
create table if not exists bl_3nf.bl_economic_regions (
economic_region_surr_id bigint primary key default nextval('bl_3nf.seq_economic_regions'),
economic_region_src_id bigint not null,
economic_region varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_economic_region_src unique (economic_region_src_id));

-- table: bl_regions
create table if not exists bl_3nf.bl_regions (
region_surr_id bigint primary key default nextval('bl_3nf.seq_regions'),
region_src_id bigint not null,
region varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_region_src unique (region_src_id));

-- table: bl_countries
create table if not exists bl_3nf.bl_countries (
country_surr_id bigint primary key default nextval('bl_3nf.seq_countries'),
country_src_id bigint not null,
country_code varchar(255) not null,
country_name varchar(255) not null,
region_surr_id bigint not null references bl_3nf.bl_regions(region_surr_id),
economic_region_surr_id bigint not null references bl_3nf.bl_economic_regions(economic_region_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_country_src unique (country_src_id));

-- table: bl_cities
create table if not exists bl_3nf.bl_cities (
city_surr_id bigint primary key default nextval('bl_3nf.seq_cities'),
city_src_id bigint not null,
city varchar(255) not null,
country_surr_id bigint not null references bl_3nf.bl_countries(country_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_city_src unique (city_src_id));

-- table: bl_addresses
create table if not exists bl_3nf.bl_addresses (
address_surr_id bigint primary key default nextval('bl_3nf.seq_addresses'),
address_src_id bigint not null,
address varchar(255) not null,
city_surr_id bigint not null references bl_3nf.bl_cities(city_surr_id),
postal_code bigint not null,
phone varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_address_src unique (address_src_id));

-- table: bl_product_categories
create table if not exists bl_3nf.bl_product_categories (
category_surr_id bigint primary key default nextval('bl_3nf.seq_categories'),
category_src_id bigint not null,
category_name varchar(255) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_category_src unique (category_src_id));

-- table: bl_products
create table if not exists bl_3nf.bl_products (
product_surr_id bigint primary key default nextval('bl_3nf.seq_products'),
product_src_id bigint not null,
product_desc varchar(255) not null,
category_surr_id bigint not null references bl_3nf.bl_product_categories(category_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_product_src unique (product_src_id));

-- table: bl_stores
create table if not exists bl_3nf.bl_stores (
store_surr_id bigint primary key default nextval('bl_3nf.seq_stores'),
store_src_id bigint not null,
manager_surr_id bigint not null,
address_surr_id bigint not null references bl_3nf.bl_addresses(address_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_store_src unique (store_src_id));

-- table: bl_employees_hist
create table if not exists bl_3nf.bl_employees_hist (
employee_surr_id bigint default nextval('bl_3nf.seq_employees'),
employee_src_id bigint not null,
first_name varchar(255) not null,
last_name varchar(255) not null,
email varchar(255) not null,
store_surr_id bigint not null references bl_3nf.bl_stores(store_surr_id),
address_surr_id bigint not null references bl_3nf.bl_addresses(address_surr_id),
start_dt date not null,
end_dt date not null,
is_active char(1) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
primary key (employee_surr_id, start_dt));

-- table: bl_customers
create table if not exists bl_3nf.bl_customers (
customer_surr_id bigint primary key default nextval('bl_3nf.seq_customers'),
customer_src_id bigint not null,
first_name varchar(255) not null,
last_name varchar(255) not null,
email varchar(255) not null,
address_surr_id bigint not null references bl_3nf.bl_addresses(address_surr_id),
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_customer_src unique (customer_src_id));

-- table: bl_sales
create table if not exists bl_3nf.bl_sales (
sales_surr_id bigint primary key default nextval('bl_3nf.seq_sales'),
sale_src_id bigint not null,
sales_date date not null,
product_surr_id bigint not null references bl_3nf.bl_products(product_surr_id),
customer_surr_id bigint not null references bl_3nf.bl_customers(customer_surr_id),
store_surr_id bigint not null references bl_3nf.bl_stores(store_surr_id),
employee_surr_id bigint not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_sale_src unique (sale_src_id));

-- table: bl_payments
create table if not exists bl_3nf.bl_payments (
payment_surr_id bigint primary key default nextval('bl_3nf.seq_payments'),
payment_src_id bigint not null,
customer_surr_id bigint not null references bl_3nf.bl_customers(customer_surr_id),
employee_surr_id bigint not null,
sales_surr_id bigint not null references bl_3nf.bl_sales(sales_surr_id),
amount numeric(10,2) not null,
source_system varchar(50) not null,
source_entity varchar(50) not null,
src_id varchar(50) not null,
insert_dt date not null,
update_dt date not null,
constraint uc_payment_src unique (payment_src_id));

commit;

-- part 3: inject default dimensional architecture rows (-1 defaults except facts)

insert into bl_3nf.bl_economic_regions (economic_region_surr_id, economic_region_src_id, economic_region, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_economic_region', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_regions (region_surr_id, region_src_id, region, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_region', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_countries (country_surr_id, country_src_id, country_code, country_name, region_surr_id, economic_region_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na', 'na_country', -1, -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_cities (city_surr_id, city_src_id, city, country_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_city', -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_addresses (address_surr_id, address_src_id, address, city_surr_id, postal_code, phone, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_address', -1, -1, 'na', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_product_categories (category_surr_id, category_src_id, category_name, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_category', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_products (product_surr_id, product_src_id, product_desc, category_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na_product', -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_stores (store_surr_id, store_src_id, manager_surr_id, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, -1, -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_employees_hist (employee_surr_id, employee_src_id, first_name, last_name, email, store_surr_id, address_surr_id, start_dt, end_dt, is_active, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na', 'na', 'na', -1, -1, '1900-01-01', '9999-12-31', 'y', 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

insert into bl_3nf.bl_customers (customer_surr_id, customer_src_id, first_name, last_name, email, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
values (-1, -1, 'na', 'na', 'na', -1, 'manual', 'default', '-1', '1900-01-01', '1900-01-01') on conflict do nothing;

commit;

-- ============================================================================
-- part 4: production dml data loading pipelines from structural source systems
-- ============================================================================

-- load: bl_economic_regions
update bl_3nf.bl_economic_regions t
set economic_region = coalesce(s.economic_region, 'na_economic_region'), update_dt = current_date    
from sa_online_sales.src_online_sales s  
where t.economic_region_src_id = s.economic_region and s.economic_region is not null;
commit;

insert into bl_3nf.bl_economic_regions (economic_region_src_id, economic_region, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.economic_region, coalesce(s.economic_region, 'na_economic_region'), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
where s.economic_region is not null and not exists (select 1 from bl_3nf.bl_economic_regions t where t.economic_region_src_id = s.economic_region);
commit;

-- load: bl_regions
update bl_3nf.bl_regions t
set region = coalesce(s.management_region, 'na_region'), update_dt = current_date    
from sa_online_sales.src_online_sales s  
where t.region_src_id = s.management_region and s.management_region is not null;
commit;

insert into bl_3nf.bl_regions (region_src_id, region, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.management_region, coalesce(s.management_region, 'na_region'), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
where s.management_region is not null and not exists (select 1 from bl_3nf.bl_regions t where t.region_src_id = s.management_region);
commit;

-- load: bl_countries
update bl_3nf.bl_countries t
set country_name = coalesce(s.country, 'na_country'), region_surr_id = coalesce(r.region_surr_id, -1), economic_region_surr_id = coalesce(e.economic_region_surr_id, -1), update_dt = current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_regions r on s.management_region = r.region_src_id  
left join bl_3nf.bl_economic_regions e on s.economic_region = e.economic_region_src_id  
where t.country_src_id = s.country and s.country is not null;
commit;

insert into bl_3nf.bl_countries (country_src_id, country_code, country_name, region_surr_id, economic_region_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.country, upper(left(coalesce(s.country, 'na'), 3)), coalesce(s.country, 'na_country'), coalesce(r.region_surr_id, -1), coalesce(e.economic_region_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_regions r on s.management_region = r.region_src_id  
left join bl_3nf.bl_economic_regions e on s.economic_region = e.economic_region_src_id  
where s.country is not null and not exists (select 1 from bl_3nf.bl_countries t where t.country_src_id = s.country);
commit;

-- load: bl_cities
update bl_3nf.bl_cities t
set city = coalesce(s.city, 'na_city'), country_surr_id = coalesce(c.country_surr_id, -1), update_dt = current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_countries c on s.country = c.country_src_id  
where t.city_src_id = s.city and s.city is not null;
commit;

insert into bl_3nf.bl_cities (city_src_id, city, country_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.city, coalesce(s.city, 'na_city'), coalesce(c.country_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_countries c on s.country = c.country_src_id  
where s.city is not null and not exists (select 1 from bl_3nf.bl_cities t where t.city_src_id = s.city);
commit;

-- load: bl_addresses
update bl_3nf.bl_addresses t
set address = coalesce(s.store_name, 'na_address'), city_surr_id = coalesce(cit.city_surr_id, -1), update_dt = current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_cities cit on s.city = cit.city_src_id  
where t.address_src_id = s.location_id::varchar and s.location_id is not null;
commit;

insert into bl_3nf.bl_addresses (address_src_id, address, city_surr_id, postal_code, phone, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.location_id::varchar, coalesce(s.store_name, 'na_address'), coalesce(cit.city_surr_id, -1), -1, 'na', 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_cities cit on s.city = cit.city_src_id  
where s.location_id is not null and not exists (select 1 from bl_3nf.bl_addresses t where t.address_src_id = s.location_id::varchar);
commit;

-- load: bl_product_categories
update bl_3nf.bl_product_categories t
set category_name = coalesce(s.subcategory, 'na_category'), update_dt = current_date    
from sa_online_sales.src_online_sales s  
where t.category_src_id = s.subcategory and s.subcategory is not null;
commit;

insert into bl_3nf.bl_product_categories (category_src_id, category_name, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.subcategory, coalesce(s.subcategory, 'na_category'), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
where s.subcategory is not null and not exists (select 1 from bl_3nf.bl_product_categories t where t.category_src_id = s.subcategory);
commit;

-- load: bl_products
update bl_3nf.bl_products t
set product_desc = coalesce(s.product_name, 'na_product'), category_surr_id = coalesce(cat.category_surr_id, -1), update_dt = current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_product_categories cat on s.subcategory = cat.category_src_id  
where t.product_src_id = s.product_id::varchar and s.product_id is not null;
commit;

insert into bl_3nf.bl_products (product_src_id, product_desc, category_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.product_id::varchar, coalesce(s.product_name, 'na_product'), coalesce(cat.category_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_product_categories cat on s.subcategory = cat.category_src_id  
where s.product_id is not null and not exists (select 1 from bl_3nf.bl_products t where t.product_src_id = s.product_id::varchar);
commit;

-- load: bl_stores
update bl_3nf.bl_stores t
set address_surr_id = coalesce(adr.address_surr_id, -1), update_dt = current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_addresses adr on s.location_id::varchar = adr.address_src_id  
where t.store_src_id = s.location_id::varchar and s.location_id is not null;
commit;

insert into bl_3nf.bl_stores (store_src_id, manager_surr_id, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.location_id::varchar, -1, coalesce(adr.address_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_addresses adr on s.location_id::varchar = adr.address_src_id  
where s.location_id is not null and not exists (select 1 from bl_3nf.bl_stores t where t.store_src_id = s.location_id::varchar);
commit;

-- load: bl_employees_hist (scd type 2 tracking engine)
insert into bl_3nf.bl_employees_hist (employee_src_id, first_name, last_name, email, store_surr_id, address_surr_id, start_dt, end_dt, is_active, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.employee_id::varchar, coalesce(s.first_name, 'na_first'), coalesce(s.last_name, 'na_last'), coalesce(s.email, 'na_email'), coalesce(st.store_surr_id, -1), -1, coalesce(s.sale_date, current_date), '9999-12-31'::date, 'y', 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_stores st on s.location_id::varchar = st.store_src_id  
where s.employee_id is not null and not exists (select 1 from bl_3nf.bl_employees_hist h where h.employee_src_id = s.employee_id::varchar);
commit;

-- load: bl_customers
update bl_3nf.bl_customers t
set first_name = 'na_first', last_name = 'na_last', update_dt = current_date    
from sa_online_sales.src_online_sales s  
where t.customer_src_id = s.customer_id::varchar and s.customer_id is not null;
commit;

insert into bl_3nf.bl_customers (customer_src_id, first_name, last_name, email, address_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.customer_id::varchar, 'na_first', 'na_last', 'na_email', -1, 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
where s.customer_id is not null and not exists (select 1 from bl_3nf.bl_customers t where t.customer_src_id = s.customer_id::varchar);
commit;

-- load: bl_sales (fact table mapping)
insert into bl_3nf.bl_sales (sale_src_id, sales_date, product_surr_id, customer_surr_id, store_surr_id, employee_surr_id, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.sale_id::varchar, coalesce(s.sale_date, current_date), coalesce(p.product_surr_id, -1), coalesce(c.customer_surr_id, -1), coalesce(st.store_surr_id, -1), coalesce(emp.employee_surr_id, -1), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_products p on s.product_id::varchar = p.product_src_id  
left join bl_3nf.bl_customers c on s.customer_id::varchar = c.customer_src_id  
left join bl_3nf.bl_stores st on s.location_id::varchar = st.store_src_id  
left join bl_3nf.bl_employees_hist emp on s.employee_id::varchar = emp.employee_src_id  
where s.sale_id is not null and not exists (select 1 from bl_3nf.bl_sales t where t.sale_src_id = s.sale_id::varchar);
commit;

-- load: bl_payments (fact table mapping)
insert into bl_3nf.bl_payments (payment_src_id, customer_surr_id, employee_surr_id, sales_surr_id, amount, source_system, source_entity, src_id, insert_dt, update_dt)
select distinct s.payment_id::varchar, coalesce(c.customer_surr_id, -1), coalesce(emp.employee_surr_id, -1), coalesce(sal.sales_surr_id, -1), coalesce(s.gross_amount, 0.00), 'sa_online_sales', 'src_online_sales', '1', current_date, current_date    
from sa_online_sales.src_online_sales s  
left join bl_3nf.bl_customers c on s.customer_id::varchar = c.customer_src_id  
left join bl_3nf.bl_employees_hist emp on s.employee_id::varchar = emp.employee_src_id  
left join bl_3nf.bl_sales sal on s.sale_id::varchar = sal.sale_src_id  
where s.payment_id is not null and not exists (select 1 from bl_3nf.bl_payments t where t.payment_src_id = s.payment_id::varchar);
commit;