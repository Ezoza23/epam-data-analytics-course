drop table if exists bl_dm.dim_product cascade;

drop sequence if exists bl_dm.seq_dim_product;

create sequence bl_dm.seq_dim_product
start with 1;

create table bl_dm.dim_product(
product_surr_id bigint primary key,
product_src_id varchar,
product_name varchar,
brand_name varchar,
category_name varchar,
start_dt date,
end_dt date,
is_active boolean,
insert_dt date,
update_dt date
);

insert into bl_dm.dim_product values
(-1,'n.a.','n.a.','n.a.','n.a.','1900-01-01','9999-12-31',true,current_date,current_date);