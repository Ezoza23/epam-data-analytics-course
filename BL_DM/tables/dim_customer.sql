drop table if exists bl_dm.dim_customer cascade;

drop sequence if exists bl_dm.seq_dim_customer;

create sequence bl_dm.seq_dim_customer
start with 1;

create table bl_dm.dim_customer(
customer_surr_id bigint primary key,
customer_src_id varchar,
customer_name varchar,
customer_email varchar,
customer_phone varchar,
start_dt date,
end_dt date,
is_active boolean,
insert_dt date,
update_dt date
);

insert into bl_dm.dim_customer values
(-1,'n.a.','n.a.','n.a.','n.a.','1900-01-01','9999-12-31',true,current_date,current_date);
