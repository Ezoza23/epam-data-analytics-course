create schema if not exists bl_3nf;
drop table if exists bl_3nf.ce_categories cascade;
create table bl_3nf.ce_categories (
category_id bigint primary key,
category_name varchar(255) not null);
drop table if exists bl_3nf.ce_brands cascade;
create table bl_3nf.ce_brands (
brand_id bigint,
brand_name varchar(255) not null,
brand_manager varchar(255),
brand_owner varchar(255),
brand_tier varchar(100),
brand_status varchar(100),
start_dt date not null,
end_dt date not null,
is_active varchar(1) not null,
primary key (brand_id, start_dt));
drop table if exists bl_3nf.ce_products cascade;
create table bl_3nf.ce_products (
product_id bigint primary key,
product_name varchar(255) not null,
product_sku varchar(100),
category_id bigint references bl_3nf.ce_categories(category_id),
brand_id bigint,
unit_weight numeric(10,2));
drop table if exists bl_3nf.ce_stores cascade;
create table bl_3nf.ce_stores (
store_id varchar(255) primary key,
store_name varchar(255) not null,
city varchar(100),
country varchar(100),
store_type varchar(50));
drop table if exists bl_3nf.ce_sales cascade;
create table bl_3nf.ce_sales (
sale_id bigint primary key,
product_id bigint references bl_3nf.ce_products(product_id),
store_id varchar(255) references bl_3nf.ce_stores(store_id),
sales_date date not null,
amount numeric(12,2) not null,
source_system varchar(50) not null);
commit;
insert into bl_3nf.ce_categories (category_id, category_name) values (-1, 'na_category') on conflict do nothing;
insert into bl_3nf.ce_brands (brand_id, brand_name, brand_manager, brand_owner, brand_tier, brand_status, start_dt, end_dt, is_active) values (-1, 'na_brand', 'na', 'na', 'na', 'na', '1900-01-01', '9999-12-31', 'y') on conflict do nothing;
insert into bl_3nf.ce_products (product_id, product_name, product_sku, category_id, brand_id, unit_weight) values (-1, 'na_product', 'na', -1, -1, 0.00) on conflict do nothing;
insert into bl_3nf.ce_stores (store_id, store_name, city, country, store_type) values ('-1', 'na_store', 'na', 'na', 'na') on conflict do nothing;
commit;
insert into bl_3nf.ce_categories (category_id, category_name)
select distinct category_id, coalesce(category_name, 'na_category')
from sa_offline_sales.ext_offline_sales 
where category_id is not null
on conflict (category_id) do nothing;
insert into bl_3nf.ce_categories (category_id, category_name)
select 999 + row_number() over(), sub_name
from (
select distinct subcategory as sub_name
from sa_online_sales.ext_online_sales
where subcategory is not null) sub_data
where sub_name not in (select category_name from bl_3nf.ce_categories)
on conflict (category_id) do nothing;
insert into bl_3nf.ce_brands (brand_id, brand_name, brand_manager, brand_owner, brand_tier, brand_status, start_dt, end_dt, is_active)
select distinct
coalesce(off.brand_id, onl.brand_id, -1),
coalesce(off.brand_name, onl.brand_name, 'na_brand'),
'na', 
coalesce(off.brand_owner, 'na'), 
coalesce(onl.brand_tier, 'na'), 
coalesce(onl.brand_status, 'na'), 
'2026-01-01'::date, 
'9999-12-31'::date, 
'y'
from sa_offline_sales.ext_offline_sales off
full outer join sa_online_sales.ext_online_sales onl on off.brand_id = onl.brand_id
where coalesce(off.brand_id, onl.brand_id) is not null
on conflict (brand_id, start_dt) do nothing;
insert into bl_3nf.ce_products (product_id, product_name, product_sku, category_id, brand_id, unit_weight)
select distinct
coalesce(off.product_id, onl.product_id, -1),
coalesce(off.product_name, onl.product_name, 'na_product'),
coalesce(onl.product_sku, 'na'),
coalesce(off.category_id, -1),
coalesce(off.brand_id, onl.brand_id, -1),
coalesce(off.unit_weight, 0.00)
from sa_offline_sales.ext_offline_sales off
full outer join sa_online_sales.ext_online_sales onl on off.product_id = onl.product_id
where coalesce(off.product_id, onl.product_id) is not null
on conflict (product_id) do nothing;
insert into bl_3nf.ce_stores (store_id, store_name, city, country, store_type)
select distinct 
location_id, 
'offline store ' || location_id, 
coalesce(location_city, 'na'), 
coalesce(location_country, 'na'), 
'offline'
from sa_offline_sales.ext_offline_sales 
where location_id is not null
on conflict (store_id) do nothing;
insert into bl_3nf.ce_stores (store_id, store_name, city, country, store_type)
select distinct 
location_id, 
coalesce(store_name, 'online portal'), 
coalesce(city, 'na'), 
coalesce(country, 'na'), 
'online'
from sa_online_sales.ext_online_sales 
where location_id is not null
on conflict (store_id) do nothing;
insert into bl_3nf.ce_sales (sale_id, product_id, store_id, sales_date, amount, source_system)
select 
src.sale_id, 
coalesce(p.product_id, -1), 
coalesce(s.store_id, '-1'), 
src.sales_date, 
src.amount, 
'offline'
from sa_offline_sales.src_offline_sales src
left join bl_3nf.ce_products p on src.product_id = p.product_id
left join bl_3nf.ce_stores s on src.store_id::varchar = s.store_id
where src.sale_id is not null
on conflict (sale_id) do nothing;
insert into bl_3nf.ce_sales (sale_id, product_id, store_id, sales_date, amount, source_system)
select 
(src.sale_id + 2000000), 
coalesce(p.product_id, -1), 
coalesce(s.store_id, '-1'), 
src.sales_date, 
src.amount, 
'online'
from sa_online_sales.src_online_sales src
left join bl_3nf.ce_products p on src.product_id = p.product_id
left join bl_3nf.ce_stores s on src.store_id::varchar = s.store_id
where src.sale_id is not null
on conflict (sale_id) do nothing;
commit;
select 'ce_categories' as table_name, count(*) from bl_3nf.ce_categories
union all
select 'ce_brands' as table_name, count(*) from bl_3nf.ce_brands
union all
select 'ce_products' as table_name, count(*) from bl_3nf.ce_products
union all
select 'ce_stores' as table_name, count(*) from bl_3nf.ce_stores
union all
select 'ce_sales (fact table)' as table_name, count(*) from bl_3nf.ce_sales;
