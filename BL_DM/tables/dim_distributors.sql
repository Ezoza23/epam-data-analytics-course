create schema if not exists bl_dm;

drop sequence if exists bl_dm.seq_dim_distributors_surr_id cascade;
create sequence bl_dm.seq_dim_distributors_surr_id
start with 1 increment by 1;

drop table if exists bl_dm.dim_distributors cascade;

create table bl_dm.dim_distributors (
distributor_surr_id bigint not null primary key,
distributor_src_id varchar(100) not null,
distributor_name varchar(255) not null,
distributor_tier varchar(50) not null,
source_system varchar(100) not null,
source_entity varchar(100) not null,
insert_dt date not null,
update_dt date not null);

alter table bl_dm.dim_distributors
add constraint uk_dim_distributors_src_id unique (distributor_src_id);

insert into bl_dm.dim_distributors (
distributor_surr_id,
distributor_src_id,
distributor_name,
distributor_tier,
source_system,
source_entity,
insert_dt,
update_dt)
values (
-1,
'-1',
'n.a.',
'n.a.',
'MANUAL',
'MANUAL',
'1990-01-01',
'1990-01-01')
on conflict (distributor_surr_id) do nothing;
