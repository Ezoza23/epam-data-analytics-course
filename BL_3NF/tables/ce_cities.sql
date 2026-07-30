create sequence if not exists bl_3nf.seq_ce_cities
start with 1 increment by 1;

create table if not exists bl_3nf.ce_cities (
city_id       bigint primary key,
city_src_id   varchar(255) not null,
city_name     varchar(255) not null,
country_id    bigint references bl_3nf.ce_countries(country_id),
insert_dt     date not null,
update_dt     date not null,
source_system varchar(100) not null,
source_entity varchar(100) not null);

insert into bl_3nf.ce_cities (
city_id, city_src_id, city_name,
country_id, insert_dt, update_dt,
source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1,
'1900-01-01', '1900-01-01',
'MANUAL', 'MANUAL')
on conflict (city_id) do nothing;