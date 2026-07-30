create sequence if not exists bl_3nf.seq_ce_subcategories
start with 1 increment by 1;

create table if not exists bl_3nf.ce_subcategories (
subcategory_id     bigint primary key,
subcategory_src_id varchar(255) not null,
subcategory_name   varchar(255) not null,
category_id        bigint references bl_3nf.ce_categories(category_id),
insert_dt           date not null,
update_dt           date not null,
source_system       varchar(100) not null,
source_entity       varchar(100) not null);

insert into bl_3nf.ce_subcategories (
subcategory_id, subcategory_src_id, subcategory_name,
category_id, insert_dt, update_dt,
source_system, source_entity)
values (-1, 'n.a.', 'n.a.', -1,
'1900-01-01', '1900-01-01',
'MANUAL', 'MANUAL')
on conflict (subcategory_id) do nothing;