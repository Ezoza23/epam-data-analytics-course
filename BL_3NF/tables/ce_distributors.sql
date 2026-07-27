create sequence if not exists bl_3nf.seq_ce_distributors
start with 1 increment by 1;

create table if not exists bl_3nf.ce_distributors (
distributor_id     bigint primary key,
distributor_src_id varchar(255) not null,
distributor_name   varchar(255) not null,
distributor_tier   varchar(100) not null,
insert_dt          date not null,
update_dt          date not null,
source_system      varchar(100) not null,
source_entity      varchar(100) not null);

insert into bl_3nf.ce_distributors (
distributor_id, distributor_src_id, distributor_name,
distributor_tier, insert_dt, update_dt,
source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.',
'1900-01-01', '1900-01-01',
'MANUAL', 'MANUAL')
on conflict (distributor_id) do nothing;