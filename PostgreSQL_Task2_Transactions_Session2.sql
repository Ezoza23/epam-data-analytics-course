-- Transaction 1
begin;
select *, xmin, xmax from public.employee;
commit;

-- Transaction 2
begin;
select txid_current();
delete from public.employee where id = 1;
commit;

-- Transaction 3
begin;
select txid_current();
update public.employee set status = 'Fired' where id = 2;
select *, xmin, xmax from public.employee e;
commit;

-- Step 3 and 4
rollback;
set session characteristics as transaction isolation level repeatable read;
show transaction isolation level;

-- Step 6
begin;
select count(*) from public.employee where status = 'Not fired';
update public.employee set status = 'Fired' where name = 'Bob';
commit;
rollback;

-- step 7
set session characteristics as transaction isolation level serializable;
begin;
select count(*) from public.employee where status = 'Not fired';
update public.employee set status = 'Fired' where name = 'Bob';
commit;