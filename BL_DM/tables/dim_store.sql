drop table if exists bl_dm.dim_store cascade;

drop sequence if exists bl_dm.seq_dim_store;

create sequence bl_dm.seq_dim_store
start with 1;

create table bl_dm.dim_store(
store_surr_id bigint primary key,
store_src_id varchar,
store_name varchar,
location_surr_id bigint,
start_dt date,
end_dt date,
is_active boolean,
insert_dt date,
update_dt date
);

insert into bl_dm.dim_store values
(-1,'n.a.','n.a.',-1,'1900-01-01','9999-12-31',true,current_date,current_date);