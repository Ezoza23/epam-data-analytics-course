-- enable the file_fdw extension 
create extension if not exists file_fdw;

-- create an external foreign server link
create server if not exists csv_files_server foreign data wrapper file_fdw;

-- create the schemas
create schema if not exists sa_offline_sales;
create schema if not exists sa_online_sales;

-- offline sales pipeline

-- foreign table with all varchar(2000) columns
create foreign table if not exists sa_offline_sales.ext_offline_sales (
transaction_date varchar(2000),
fiscal_quarter varchar(2000),
day_of_week varchar(2000),
distributor_id varchar(2000),
distributor_name varchar(2000),
distributor_col3 varchar(2000),
distributor_col4 varchar(2000),
distributor_col5 varchar(2000),
distributor_col6 varchar(2000),
product_id varchar(2000),
product_name varchar(2000),
product_desc varchar(2000),
category_id varchar(2000),
category_name varchar(2000),
unit_weight varchar(2000),
brand_id varchar(2000),
brand_name varchar(2000),
brand_owner varchar(2000),
brand_origin varchar(2000),
brand_market varchar(2000),
brand_established varchar(2000),
location_id varchar(2000),
location_state varchar(2000),
location_country varchar(2000),
location_city varchar(2000),
location_region varchar(2000),
location_postal varchar(2000),
quantity_sold varchar(2000),
unit_price varchar(2000),
gross_amount varchar(2000)) server csv_files_server
options (
filename 'c:/data/offline_sales_source.csv',
format 'csv',
header 'true',
delimiter ',');

-- staging src table
create table if not exists sa_offline_sales.src_offline_sales (
transaction_date varchar(2000),
fiscal_quarter varchar(2000),
day_of_week varchar(2000),
distributor_id varchar(2000),
distributor_name varchar(2000),
distributor_col3 varchar(2000),
distributor_col4 varchar(2000),
distributor_col5 varchar(2000),
distributor_col6 varchar(2000),
product_id varchar(2000),
product_name varchar(2000),
product_desc varchar(2000),
category_id varchar(2000),
category_name varchar(2000),
unit_weight varchar(2000),
brand_id varchar(2000),
brand_name varchar(2000),
brand_owner varchar(2000),
brand_origin varchar(2000),
brand_market varchar(2000),
brand_established varchar(2000),
location_id varchar(2000),
location_state varchar(2000),
location_country varchar(2000),
location_city varchar(2000),
location_region varchar(2000),
location_postal varchar(2000),
quantity_sold varchar(2000),
unit_price varchar(2000),
gross_amount varchar(2000));

-- direct 1:1 insert mapping with deduplication logic
insert into sa_offline_sales.src_offline_sales (
transaction_date, fiscal_quarter, day_of_week, distributor_id, distributor_name,
distributor_col3, distributor_col4, distributor_col5, distributor_col6, product_id,
product_name, product_desc, category_id, category_name, unit_weight, brand_id,
brand_name, brand_owner, brand_origin, brand_market, brand_established, location_id,
location_state, location_country, location_city, location_region, location_postal,
quantity_sold, unit_price, gross_amount)
with deduplicated_offline as (
select 
transaction_date, fiscal_quarter, day_of_week, distributor_id, distributor_name,
distributor_col3, distributor_col4, distributor_col5, distributor_col6, product_id,
product_name, product_desc, category_id, category_name, unit_weight, brand_id,
brand_name, brand_owner, brand_origin, brand_market, brand_established, location_id,
location_state, location_country, location_city, location_region, location_postal,
quantity_sold, unit_price, gross_amount,
row_number() over(partition by product_id, transaction_date order by transaction_date desc) as row_num
from sa_offline_sales.ext_offline_sales)
select 
transaction_date, fiscal_quarter, day_of_week, distributor_id, distributor_name,
distributor_col3, distributor_col4, distributor_col5, distributor_col6, product_id,
product_name, product_desc, category_id, category_name, unit_weight, brand_id,
brand_name, brand_owner, brand_origin, brand_market, brand_established, location_id,
location_state, location_country, location_city, location_region, location_postal,
quantity_sold, unit_price, gross_amount
from deduplicated_offline
where row_num = 1;

commit;

-- ============================================================================
-- online sales pipeline
-- ============================================================================

-- foreign table with all varchar(2000) columns
create foreign table if not exists sa_online_sales.ext_online_sales (
sale_date varchar(2000),
calendar_r varchar(2000),
calendar_y varchar(2000),
employee_id varchar(2000),
first_name varchar(2000),
last_name varchar(2000),
email varchar(2000),
job_title varchar(2000),
department varchar(2000),
hire_date varchar(2000),
distributor_col1 varchar(2000),
distributor_col2 varchar(2000),
distributor_col3 varchar(2000),
distributor_col4 varchar(2000),
payment_type varchar(2000),
contract_type varchar(2000),
location_id varchar(2000),
store_name varchar(2000),
city varchar(2000),
country varchar(2000),
management varchar(2000),
economic_indicator varchar(2000),
product_id varchar(2000),
product_sku varchar(2000),
product_name varchar(2000),
subcategory varchar(2000),
package_type varchar(2000),
is_perishable varchar(2000),
brand_id varchar(2000),
brand_name varchar(2000),
brand_market varchar(2000),
brand_tier varchar(2000),
global_premium varchar(2000),
brand_status varchar(2000),
sale_id varchar(2000),
payment_id varchar(2000),
gross_amount varchar(2000)) server csv_files_server
options (
filename 'c:/data/online_sales_source.csv',
format 'csv',
header 'true',
delimiter ',');

-- staging src table
create table if not exists sa_online_sales.src_online_sales (
sale_date varchar(2000),
calendar_r varchar(2000),
calendar_y varchar(2000),
employee_id varchar(2000),
first_name varchar(2000),
last_name varchar(2000),
email varchar(2000),
job_title varchar(2000),
department varchar(2000),
hire_date varchar(2000),
distributor_col1 varchar(2000),
distributor_col2 varchar(2000),
distributor_col3 varchar(2000),
distributor_col4 varchar(2000),
payment_type varchar(2000),
contract_type varchar(2000),
location_id varchar(2000),
store_name varchar(2000),
city varchar(2000),
country varchar(2000),
management varchar(2000),
economic_indicator varchar(2000),
product_id varchar(2000),
product_sku varchar(2000),
product_name varchar(2000),
subcategory varchar(2000),
package_type varchar(2000),
is_perishable varchar(2000),
brand_id varchar(2000),
brand_name varchar(2000),
brand_market varchar(2000),
brand_tier varchar(2000),
global_premium varchar(2000),
brand_status varchar(2000),
sale_id varchar(2000),
payment_id varchar(2000),
gross_amount varchar(2000));

-- direct 1:1 insert mapping with deduplication logic
insert into sa_online_sales.src_online_sales (
sale_date, calendar_r, calendar_y, employee_id, first_name, last_name, email,
job_title, department, hire_date, distributor_col1, distributor_col2, distributor_col3,
distributor_col4, payment_type, contract_type, location_id, store_name, city, country,
management, economic_indicator, product_id, product_sku, product_name, subcategory,
package_type, is_perishable, brand_id, brand_name, brand_market, brand_tier,
global_premium, brand_status, sale_id, payment_id, gross_amount)
with deduplicated_online as (
select 
sale_date, calendar_r, calendar_y, employee_id, first_name, last_name, email,
job_title, department, hire_date, distributor_col1, distributor_col2, distributor_col3,
distributor_col4, payment_type, contract_type, location_id, store_name, city, country,
management, economic_indicator, product_id, product_sku, product_name, subcategory,
package_type, is_perishable, brand_id, brand_name, brand_market, brand_tier,
global_premium, brand_status, sale_id, payment_id, gross_amount,
row_number() over(partition by sale_id order by sale_date desc) as row_num
from sa_online_sales.ext_online_sales)
select 
sale_date, calendar_r, calendar_y, employee_id, first_name, last_name, email,
job_title, department, hire_date, distributor_col1, distributor_col2, distributor_col3,
distributor_col4, payment_type, contract_type, location_id, store_name, city, country,
management, economic_indicator, product_id, product_sku, product_name, subcategory,
package_type, is_perishable, brand_id, brand_name, brand_market, brand_tier,
global_premium, brand_status, sale_id, payment_id, gross_amount
from deduplicated_online
where row_num = 1;

commit;

-- ============================================================================
-- verification sanity checks
-- ============================================================================
select * from sa_offline_sales.ext_offline_sales limit 5;
select * from sa_offline_sales.src_offline_sales limit 5;

select * from sa_online_sales.ext_online_sales limit 5;
select * from sa_online_sales.src_online_sales limit 5;