create schema if not exists sa_offline_sales;

create table if not exists sa_offline_sales.src_offline_sales (
transaction_date       varchar(4000),
fiscal_quarter         varchar(4000),
day_of_week            varchar(4000),
distributor_id         varchar(4000),
distributor_name       varchar(4000),
distributor_country    varchar(4000),
distributor_city       varchar(4000),
distributor_type       varchar(4000),
distributor_tier       varchar(4000),
product_id             varchar(4000),
product_name           varchar(4000),
product_description    varchar(4000),
category_id            varchar(4000),
category_name          varchar(4000),
unit_weight            varchar(4000),
brand_id               varchar(4000),
brand_name             varchar(4000),
brand_owner            varchar(4000),
brand_origin_country   varchar(4000),
brand_market_segment   varchar(4000),
brand_established_year varchar(4000),
location_id            varchar(4000),
location_street        varchar(4000),
location_city          varchar(4000),
location_country       varchar(4000),
location_region        varchar(4000),
location_postal_code   varchar(4000),
quantity_sold          varchar(4000),
unit_price             varchar(4000),
gross_amount           varchar(4000));

truncate table sa_offline_sales.src_offline_sales;

insert into sa_offline_sales.src_offline_sales
select * from sa_offline_sales.ext_offline_sales;
