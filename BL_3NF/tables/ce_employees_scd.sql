create sequence if not exists bl_3nf.seq_ce_employees_scd
start with 1 increment by 1;

create table if not exists bl_3nf.ce_employees_scd (
employee_id      bigint not null,
employee_src_id  varchar(255) not null,
first_name       varchar(100) not null,
last_name        varchar(100) not null,
email            varchar(255) not null,
job_title        varchar(100) not null,
department       varchar(100) not null,
start_dt         date not null,
end_dt           date not null,
is_active        varchar(1) not null,
insert_dt        date not null,
source_system    varchar(100) not null,
source_entity    varchar(100) not null,
constraint pk_ce_employees_scd primary key (employee_id, start_dt));

insert into bl_3nf.ce_employees_scd (
employee_id, employee_src_id, first_name, last_name,
email, job_title, department, start_dt, end_dt,
is_active, insert_dt, source_system, source_entity)
values (-1, 'n.a.', 'n.a.', 'n.a.', 'n.a.',
'n.a.', 'n.a.', '1900-01-01', '9999-12-31',
'Y', '1900-01-01', 'MANUAL', 'MANUAL')
on conflict (employee_id, start_dt) do nothing;