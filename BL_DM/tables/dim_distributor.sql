drop table if exists bl_dm.dim_distributor cascade;

drop sequence if exists bl_dm.seq_dim_distributor;

create sequence bl_dm.seq_dim_distributor
start with 1;

create table bl_dm.dim_distributor(
distributor_surr_id bigint primary key,
distributor_src_id varchar,
distributor_name varchar,
distributor_tier varchar,
start_dt date,
end_dt date,
is_active boolean,
insert_dt date,
update_dt date
);

insert into bl_dm.dim_distributor values
(-1,'n.a.','n.a.','n.a.','1900-01-01','9999-12-31',true,current_date,current_date);