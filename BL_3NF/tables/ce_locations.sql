create sequence if not exists bl_3nf.seq_ce_locations
start with 1 increment by 1;

create table if not exists bl_3nf.ce_locations (
location_id     bigint primary key,
location_src_id varchar(255) not null,
street_address  varchar(255) not null,
postal_code     varchar(50) not null,
city_id         bigint references bl_3nf.ce_cities(city_id),
insert_dt       date not null,
update_dt       date not null,
source_system   varchar(100) not null,
source_entity   varchar(100) not null);

insert into bl_3nf.ce_locations (
location_id, location_src_id, street_address,
postal_code, city_id, insert_dt, update_dt,
source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', -1,
'1900-01-01', '1900-01-01',
'MANUAL', 'MANUAL')
on conflict (location_id) do nothing;