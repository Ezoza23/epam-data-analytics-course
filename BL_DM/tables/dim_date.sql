drop table if exists bl_dm.dim_date cascade;

drop sequence if exists bl_dm.seq_dim_date;

create sequence bl_dm.seq_dim_date
start with 1;

create table bl_dm.dim_date(
date_surr_id bigint primary key,
date_src_id date,
day_number int,
month_number int,
month_name varchar,
quarter_number int,
year_number int,
insert_dt date,
update_dt date
);

insert into bl_dm.dim_date values
(-1,'1900-01-01',0,0,'n.a.',0,0,current_date,current_date);