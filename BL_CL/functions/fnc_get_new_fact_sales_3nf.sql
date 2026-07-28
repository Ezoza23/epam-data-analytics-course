create or replace function bl_cl.fnc_get_new_fact_sales()
returns table(
sale_date date,
customer_src_id varchar,
product_src_id varchar,
location_src_id varchar,
store_name varchar,
distributor_src_id varchar,
quantity numeric,
unit_price numeric,
gross_amount numeric,
source_system varchar,
source_entity varchar
)
as $$
begin

return query

select
src.transaction_date::date,
null::varchar,
src.product_id::varchar,
src.location_id::varchar,
null::varchar,
src.distributor_id::varchar,
src.quantity_sold::numeric,
src.unit_price::numeric,
src.gross_amount::numeric,
'sa_offline'::varchar,
'src_offline_sales'::varchar
from sa_offline_sales.src_offline_sales src
where src.transaction_date is not null

union all

select
src.sale_date::date,
src.email::varchar,
src.product_id::varchar,
src.location_id::varchar,
src.store_name::varchar,
src.distributor_id::varchar,
null::numeric,
null::numeric,
src.gross_amount::numeric,
'sa_online'::varchar,
'src_online_sales'::varchar
from sa_online_sales.src_online_sales src
where src.sale_date is not null;

end;
$$ language plpgsql;
