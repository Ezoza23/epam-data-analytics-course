-- Transaction 1
drop table if exists public.employee;

create table public.employee (
id serial,
name varchar,
status varchar
);

begin;
select txid_current();
insert into public.employee (name, status) 
values ('Alice', 'Not fired');
select *, xmin, xmax from public.employee;
commit;

-- Transaction 2
begin;
select *, xmin, xmax from public.employee;
commit;

-- Transaction 3
insert into public.employee (id, name, status) values (2, 'Alice', 'Not fired');
begin;
select *, xmin, xmax from public.employee e;
commit;

-- Step 3 and 4
rollback;
set session characteristics as transaction isolation level repeatable read;
show transaction isolation level;

-- Step 5
begin;
select *, xmin, xmax, cmin, cmax from public.employee;


-- step 6
truncate table public.employee;
insert into public.employee (name, status) values ('Alice', 'Not fired'), ('Bob', 'Not fired');

begin;
select count(*) from public.employee where status = 'Not fired';
update public.employee set status = 'Fired' where name = 'Alice';
commit;
rollback;
-- step 7
truncate table public.employee;
insert into public.employee (name, status) values ('Alice', 'Not fired'), ('Bob', 'Not fired');
set session characteristics as transaction isolation level serializable;
begin;
select count(*) from public.employee where status = 'Not fired';
update public.employee set status = 'Fired' where name = 'Alice';
commit;