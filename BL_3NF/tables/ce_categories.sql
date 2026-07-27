create sequence if not exists bl_3nf.seq_ce_categories
start with 1 increment by 1;

create table if not exists bl_3nf.ce_categories (
category_id     bigint primary key,
category_src_id varchar(255) not null,
category_name   varchar(255) not null,
insert_dt       date not null,
update_dt       date not null,
source_system   varchar(100) not null,
source_entity   varchar(100) not null);

insert into bl_3nf.ce_categories (
category_id, category_src_id, category_name,
insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.',
'1900-01-01', '1900-01-01',
'MANUAL', 'MANUAL')
on conflict (category_id) do nothing;