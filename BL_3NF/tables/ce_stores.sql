create sequence if not exists bl_3nf.seq_ce_stores
start with 1 increment by 1;

create table if not exists bl_3nf.ce_stores (
store_id       bigint primary key,
store_src_id   varchar(255) not null,
store_name     varchar(255) not null,
location_id    bigint references bl_3nf.ce_locations(location_id),
insert_dt      date not null,
update_dt      date not null,
source_system  varchar(100) not null,
source_entity  varchar(100) not null);

insert into bl_3nf.ce_stores (
store_id, store_src_id, store_name,
location_id, insert_dt, update_dt,
source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1,
'1900-01-01', '1900-01-01',
'MANUAL', 'MANUAL')
on conflict (store_id) do nothing;