create sequence if not exists bl_3nf.seq_ce_products
start with 1 increment by 1;

create table if not exists bl_3nf.ce_products (
product_id     bigint primary key,
product_src_id varchar(255) not null,
product_name   varchar(255) not null,
brand_id       bigint references bl_3nf.ce_brands(brand_id),
subcategory_id bigint references bl_3nf.ce_subcategories(subcategory_id),
insert_dt      date not null,
update_dt      date not null,
source_system  varchar(100) not null,
source_entity  varchar(100) not null);

insert into bl_3nf.ce_products (
product_id, product_src_id, product_name,
brand_id, subcategory_id, insert_dt, update_dt,
source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1, -1,
'1900-01-01', '1900-01-01',
'MANUAL', 'MANUAL')
on conflict (product_id) do nothing;