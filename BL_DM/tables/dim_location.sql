drop table if exists bl_dm.dim_location cascade;

drop sequence if exists bl_dm.seq_dim_location;

create sequence bl_dm.seq_dim_location
start with 1;

create table bl_dm.dim_location(
location_surr_id bigint primary key,
location_src_id varchar,
street_address varchar,
postal_code varchar,
city varchar,
country varchar,
start_dt date,
end_dt date,
is_active boolean,
insert_dt date,
update_dt date
);

insert into bl_dm.dim_location values
(-1,'n.a.','n.a.','n.a.','n.a.','n.a.','1900-01-01','9999-12-31',true,current_date,current_date);