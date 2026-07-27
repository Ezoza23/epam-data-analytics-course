create schema if not exists bl_cl;

create table if not exists bl_cl.log_table (
log_id        int generated always as identity primary key,
log_dt        timestamp default now(),
proc_name     varchar(100),
rows_affected int,
log_msg       text);

do $$ 
begin
if not exists (select from pg_catalog.pg_roles where rolname = 'bl_cl') then
create role bl_cl with login password 'bl_cl_password';
end if;
end $$;

grant usage on schema bl_3nf to bl_cl;
grant select, insert, update, delete on all tables in schema bl_3nf to bl_cl;
grant usage, select on all sequences in schema bl_3nf to bl_cl;
