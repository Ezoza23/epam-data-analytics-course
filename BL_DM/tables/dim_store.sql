drop table if exists bl_dm.dim_store cascade;
drop sequence if exists bl_dm.seq_dim_store;

create sequence bl_dm.seq_dim_store start 1 increment 1;

create table bl_dm.dim_store (
store_surr_id bigint primary key,
store_src_id varchar(50) not null,
store_name varchar(255) not null,
location_name varchar(500) not null,
start_dt date not null,
end_dt date not null,
is_active char(1) not null,
insert_dt date not null,
update_dt date not null,
source_entity varchar(100) not null,
source_system varchar(100) not null
);

insert into bl_dm.dim_store values (
-1,
'n.a.',
'n.a.',
'n.a.',
date '1900-01-01',
date '9999-12-31',
'Y',
date '1900-01-01',
date '1900-01-01',
'MANUAL',
'MANUAL'
);