-- Enable the file_fdw extension 
CREATE EXTENSION IF NOT EXISTS file_fdw;
-- Create an external foreign server link
CREATE SERVER csv_files_server FOREIGN DATA WRAPPER file_fdw;

-- Create the schemas
CREATE SCHEMA IF NOT EXISTS sa_offline_sales;
CREATE SCHEMA IF NOT EXISTS sa_online_sales;

CREATE FOREIGN TABLE sa_offline_sales.ext_offline_sales (
transaction_date   DATE,
fiscal_quarter     VARCHAR(50),
day_of_week        VARCHAR(50),
distributor_id     INT,          
distributor_name   VARCHAR(255),
distributor_col3   VARCHAR(255), 
distributor_col4   VARCHAR(255), 
distributor_col5   VARCHAR(255), 
distributor_col6   VARCHAR(255),
product_id         INT,          
product_name       VARCHAR(255),
product_desc       TEXT,
category_id        INT,
category_name      VARCHAR(255),
unit_weight        NUMERIC(10,2),
brand_id           INT,
brand_name         VARCHAR(255),
brand_owner        VARCHAR(255),
brand_origin       VARCHAR(255),
brand_market       VARCHAR(255),
brand_established  INT,
location_id        VARCHAR(255),
location_state     VARCHAR(255),
location_country   VARCHAR(255),
location_city      VARCHAR(255),
location_region    VARCHAR(255),
location_postal    VARCHAR(255),
quantity_sold      INT,
unit_price         NUMERIC(10,2),
gross_amount       NUMERIC(12,2)
) SERVER csv_files_server
OPTIONS (
filename 'C:/data/offline_sales_source.csv',
format 'csv',
header 'true',
delimiter ',');

INSERT INTO sa_offline_sales.src_offline_sales (
sale_id, product_id, store_id, sales_date, amount, update_dt)
WITH deduplicated_offline AS (
SELECT 
ROW_NUMBER() OVER() as sale_id, 
product_id,
DENSE_RANK() OVER (ORDER BY location_id) as store_id, 
transaction_date as sales_date,
gross_amount as amount,
transaction_date as update_dt,
ROW_NUMBER() OVER(PARTITION BY product_id, transaction_date ORDER BY transaction_date DESC) as row_num
FROM sa_offline_sales.ext_offline_sales)
SELECT sale_id, product_id, store_id, sales_date, amount, update_dt
FROM deduplicated_offline
WHERE row_num = 1;


CREATE FOREIGN TABLE sa_online_sales.ext_online_sales (
sale_date         DATE,
calendar_r        VARCHAR(50),  
calendar_y        INT,          
employee_id       INT,
first_name        VARCHAR(100),
last_name         VARCHAR(100),
email             VARCHAR(255),
job_title         VARCHAR(100),
department        VARCHAR(100),
hire_date         DATE,
distributor_col1  VARCHAR(255),
distributor_col2  VARCHAR(255),
distributor_col3  VARCHAR(255),
distributor_col4  VARCHAR(255),
payment_type      VARCHAR(50),
contract_type     VARCHAR(50),
location_id       VARCHAR(255),
store_name        VARCHAR(255),
city              VARCHAR(100),
country           VARCHAR(100),
management        VARCHAR(100),
economic_indicator VARCHAR(100),
product_id        INT,
product_sku       VARCHAR(100),
product_name      VARCHAR(255),
subcategory       VARCHAR(100),
package_type      VARCHAR(100),
is_perishable     VARCHAR(10),
brand_id          INT,
brand_name        VARCHAR(100),
brand_market      VARCHAR(100),
brand_tier        VARCHAR(100),
global_premium    VARCHAR(10),
brand_status      VARCHAR(50),
sale_id           BIGINT,       
payment_id        BIGINT,       
gross_amount      NUMERIC(12,2)
) SERVER csv_files_server
OPTIONS (
filename 'C:/data/online_sales_source.csv',
format 'csv',
header 'true',
delimiter ',');

INSERT INTO sa_online_sales.src_online_sales (
sale_id, payment_id, product_id, customer_id, store_id, sales_date, amount, update_dt
)
WITH deduplicated_online AS (
SELECT 
sale_id,
payment_id,
product_id,
NULL::BIGINT as customer_id, -- Setting to NULL as customer_id isn't explicitly in this file
DENSE_RANK() OVER (ORDER BY location_id) as store_id, 
sale_date as sales_date,
gross_amount as amount,
sale_date as update_dt,
ROW_NUMBER() OVER(PARTITION BY sale_id ORDER BY sale_date DESC) as row_num
FROM sa_online_sales.ext_online_sales
)
SELECT sale_id, payment_id, product_id, customer_id, store_id, sales_date, amount, update_dt
FROM deduplicated_online
WHERE row_num = 1;


SELECT * FROM sa_offline_sales.ext_offline_sales LIMIT 5;
SELECT * FROM sa_offline_sales.src_offline_sales LIMIT 5;

SELECT * FROM sa_online_sales.ext_online_sales LIMIT 5;
SELECT * FROM sa_online_sales.src_online_sales LIMIT 5;
