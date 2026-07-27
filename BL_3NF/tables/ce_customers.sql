create sequence if not exists bl_3nf.seq_ce_customers start with 1 increment by 1;

create table if not exists bl_3nf.ce_customers (
customer_id    bigint primary key,
customer_src_id varchar(255) not null,
first_name     varchar(100) not null,
last_name      varchar(100) not null,
email          varchar(255) not null,
insert_dt      date not null,
update_dt      date not null,
source_system  varchar(100) not null,
source_entity  varchar(100) not null);

-- Default row insertion
insert into bl_3nf.ce_customers (customer_id, customer_src_id, first_name, last_name, email, insert_dt, update_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', 'n.a.', '1900-01-01', '1900-01-01', 'MANUAL', 'MANUAL') on conflict (customer_id) do nothing;
create sequence if not exists bl_3nf.seq_ce_economic_regions start with 1 increment by 1;
