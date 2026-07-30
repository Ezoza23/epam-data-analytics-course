create schema if not exists sa_online_sales;
create extension if not exists file_fdw;

create server if not exists file_server foreign data wrapper file_fdw;

create foreign table if not exists sa_online_sales.ext_online_sales (
sale_date            varchar(4000),
calendar_month_num   varchar(4000),
calendar_year        varchar(4000),
employee_id          varchar(4000),
first_name           varchar(4000),
last_name            varchar(4000),
email                varchar(4000),
job_title            varchar(4000),
department           varchar(4000),
hire_date            varchar(4000),
distributor_id       varchar(4000),
distributor_name     varchar(4000),
distributor_status   varchar(4000),
distributor_region   varchar(4000),
payment_terms        varchar(4000),
contract_type        varchar(4000),
location_id          varchar(4000),
store_name           varchar(4000),
city                 varchar(4000),
country              varchar(4000),
management_region    varchar(4000),
economic_region      varchar(4000),
product_id           varchar(4000),
product_sku          varchar(4000),
product_name         varchar(4000),
subcategory_name     varchar(4000),
package_type         varchar(4000),
is_perishable        varchar(4000),
brand_id             varchar(4000),
brand_name           varchar(4000),
brand_manager        varchar(4000),
brand_tier           varchar(4000),
global_presence_flag varchar(4000),
brand_status         varchar(4000),
sale_id              varchar(4000),
payment_id           varchar(4000),
gross_amount         varchar(4000))
server file_server
options (
filename 'C:/data/online_sales_source.csv',
format 'csv',
header 'true',
delimiter ',');
