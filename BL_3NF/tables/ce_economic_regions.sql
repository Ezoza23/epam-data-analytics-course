create sequence if not exists bl_3nf.seq_ce_economic_regions start with 1 increment by 1;

create table if not exists bl_3nf.ce_economic_regions (
economic_region_id   bigint primary key,
economic_region_src_id varchar(255) not null,
economic_region_name   varchar(255) not null,
insert_dt            date not null,
update_dt            date not null,
source_system        varchar(100) not null,
source_entity        varchar(100) not null);

-- Default row insertion
insert into bl_3nf.ce_economic_regions (economic_region_id, economic_region_src_id, economic_region_name, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (economic_region_id) do nothing;
create table if not exists bl_3nf.ce_regions (
region_id     bigint primary key,
region_src_id varchar(255) not null,
region_name   varchar(255) not null,
insert_dt     date not null,
update_dt     date not null,
source_system varchar(100) not null,
source_entity varchar(100) not null);