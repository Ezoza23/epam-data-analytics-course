-- task 1
create table labs.test_index_plan (
    num float not null,
    load_date timestamptz not null
);
insert into labs.test_index_plan (num, load_date)
select random(), x
from generate_series(
    '2017-01-01 00:00:00'::timestamptz,
    '2021-12-31 23:59:59'::timestamptz,
    '10 seconds'::interval
) x;
-- deactivate parallel gathering workers first
set max_parallel_workers_per_gather = 0;

-- query a: standard plan estimation (does not actually run the query)
explain
select *
from labs.test_index_plan
where load_date between '2021-09-01 00:00:00' and '2021-10-31 23:59:59'
order by 1;

-- query b: actual runtime execution analysis
explain analyze
select *
from labs.test_index_plan
where load_date between '2021-09-01 00:00:00' and '2021-10-31 23:59:59'
order by 1;

-- query c: actual execution with precise data block/buffer usage info
explain (analyze, buffers)
select *
from labs.test_index_plan
where load_date between '2021-09-01 00:00:00' and '2021-10-31 23:59:59'
order by 1;

-- task 2
-- create a traditional b-tree index on the load_date column
create index idx_test_index_load_date on labs.test_index_plan (load_date);

-- run performance check using the b-tree index
set max_parallel_workers_per_gather = 0;

explain (analyze, buffers)
select *
from labs.test_index_plan
where load_date between '2021-09-01 00:00:00' and '2021-10-31 23:59:59'
order by 1;

-- modify select to fetch only the indexed column
explain (analyze, buffers)
select load_date
from labs.test_index_plan
where load_date between '2021-09-01 00:00:00' and '2021-10-31 23:59:59';

-- drop the b-tree index
drop index if exists labs.idx_test_index_load_date;

-- create a brin index on the same column
create index idx_test_index_brin on labs.test_index_plan using brin (load_date);

-- re-run the performance analysis
explain (analyze, buffers)
select *
from labs.test_index_plan
where load_date between '2021-09-01 00:00:00' and '2021-10-31 23:59:59'
order by 1;

-- task 3
-- create the test inserts table
create table labs.test_inserts (
    num float not null,
    load_date timestamptz not null
);

-- add a b-tree index on the load_date column
create index idx_test_inserts_load_date on labs.test_inserts (load_date);

-- bulk insert into target table by selecting from our primary plan table
insert into labs.test_inserts (num, load_date)
select num, load_date
from labs.test_index_plan;

-- create the employee primary destination table
create table labs.emp (
    empno numeric(4) not null constraint emp_pk primary key,
    ename varchar(10) unique,
    job varchar(9),
    mgr numeric(4),
    hiredate date
);

-- execute optimized bulk multi-row insert statement
insert into labs.emp (empno, ename, job, mgr, hiredate) values
(1, 'SMITH', 'CLERK', 13, '1980-12-17'),
(2, 'ALLEN', 'SALESMAN', 6, '1981-02-20'),
(3, 'WARD', 'SALESMAN', 6, '1981-02-22'),
(4, 'JONES', 'MANAGER', 9, '1981-04-02'),
(5, 'MARTIN', 'SALESMAN', 6, '1981-09-28'),
(6, 'BLAKE', 'MANAGER', 9, '1981-05-01'),
(7, 'CLARK', 'MANAGER', 9, '1981-06-09'),
(8, 'SCOTT', 'ANALYST', 4, '1987-04-19'),
(9, 'KING', 'PRESIDENT', null, '1981-11-17'),
(10, 'TURNER', 'SALESMAN', 6, '1981-09-08'),
(11, 'ADAMS', 'CLERK', 8, '1987-05-23'),
(12, 'JAMES', 'CLERK', 6, '1981-12-03'),
(13, 'FORD', 'ANALYST', 4, '1981-12-03'),
(14, 'MILLER', 'CLERK', 7, '1982-01-23');

-- task 4
-- export full table with load_date forced to use quotes, and num unquoted
copy labs.test_index_plan to 'c:\labs\test_index_plan.csv' 
with (format csv, header true, delimiter ',', force_quote (load_date));

-- export a specific 12-hour sub-interval to a separate file
copy (
    select * 
    from labs.test_index_plan 
    where load_date between '2021-09-01 00:00:00' and '2021-09-01 11:59:59'
) to 'c:\labs\test_index_plan_short.csv' 
with (format csv, header true, delimiter ',');

-- create the target destination table for importing
create table labs.test_copy (
    num float not null,
    load_date timestamptz not null
);

-- add the required b-tree index to the new table
create index idx_test_copy_load_date on labs.test_copy (load_date);

-- bulk import the records from your full csv file
copy labs.test_copy 
from 'c:\labs\test_index_plan.csv' 
with (format csv, header true, delimiter ',');

-- task 5
-- execute the combined single-statement upsert transaction
insert into labs.emp (empno, ename, job, mgr, hiredate) values
(1, 'SMITH', 'MANAGER', 13, '2021-12-01'),
(14, 'KELLY', 'CLERK', 1, '2021-12-01'),
(15, 'HANNAH', 'CLERK', 1, '2021-12-01'),
(11, 'ADAMS', 'SALESMAN', 8, '2021-12-01'),
(4, 'JONES', 'ANALYST', 9, '2021-12-01')
on conflict (empno) do update set
    ename = excluded.ename,
    job = excluded.job,
    mgr = excluded.mgr,
    hiredate = excluded.hiredate;

-- query the results to confirm updates and additions
select * 
from labs.emp 
where empno in (1, 4, 11, 14, 15)
order by empno;