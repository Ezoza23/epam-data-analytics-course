drop table if exists test_joins_a cascade;
drop table if exists test_joins_b cascade;
drop table if exists test_joins_c cascade;
drop table if exists orders cascade;
drop table if exists stores cascade;
drop table if exists order_log cascade;

create table test_joins_a (id1 int, id2 int);
create table test_joins_b (id1 int, id2 int);

insert into test_joins_a select generate_series(1, 10000), 3;
insert into test_joins_b select generate_series(1, 10000), 3;

analyze test_joins_a;
analyze test_joins_b;

-- 1. join methods

-- 1.1 task 1: nested loop join
explain analyze
select * from test_joins_a a, test_joins_b b
where a.id1 > b.id1;

explain analyze
select * from test_joins_a a
cross join test_joins_b b;

-- 1.2 task 2: hash join & hash semi join
explain analyze
select * from test_joins_a a, test_joins_b b
where a.id1 = b.id1;

explain analyze
select * from test_joins_a a
where exists (
select 1 from test_joins_b b where a.id1 = b.id1);

set enable_hashjoin = off;

explain analyze
select * from test_joins_a a, test_joins_b b
where a.id1 = b.id1;

set enable_hashjoin = on;

-- 1.3 task 3: merge join
explain analyze
select * from test_joins_a a
join test_joins_b b on a.id1 = b.id1
order by a.id1;

set enable_mergejoin = off;

explain analyze
select * from test_joins_a a
join test_joins_b b on a.id1 = b.id1
order by a.id1;

set enable_mergejoin = on;

-- 2. join order and lateral join

-- 2.1 task 4: changing join order & join_collapse_limit
create table test_joins_c (id1 int, id2 int);
insert into test_joins_c
select generate_series(1, 1000000), (random() * 10)::int;

analyze test_joins_c;

show join_collapse_limit;

explain analyze
select c.id2
from test_joins_b b
join test_joins_a a on (b.id1 = a.id1)
left join test_joins_c c on (c.id1 = b.id1);

set join_collapse_limit = 1;

explain analyze
select c.id2
from test_joins_b b
join test_joins_a a on (b.id1 = a.id1)
left join test_joins_c c on (c.id1 = b.id1);

set join_collapse_limit = 8;

-- 2.2 task 5: lateral join
-- Fix the order_cost generation in the orders table setup:
create table orders as
select id AS order_id,
(random() * 1000)::int as order_cost,  
'order_number_' || id as order_num
from generate_series(1, 1000) as id;

create table stores (
store_id int,
store_name text,
max_order_cost int);

insert into stores values
(1, 'grocery shop', 800),
(2, 'bakery', 100),
(3, 'manufactured goods', 3000);

analyze orders;
analyze stores;

select s.store_name, o_top.order_id, o_top.order_cost
from stores s
cross join lateral (
select o.order_id, o.order_cost
from orders o
where o.order_cost < s.max_order_cost
order by o.order_cost desc
limit 10) o_top;

-- 3. common table expressions (ctes)

-- 3.1 task 6: recursive cte
with recursive emp_hierarchy as (
select empno, mgr, ename, ename::varchar(10) as mngname, 1 as lvl
from labs.emp
where mgr is null
union all
select e.empno, e.mgr, e.ename, h.ename::varchar(10) as mngname, h.lvl + 1
from labs.emp e
join emp_hierarchy h on e.mgr = h.empno)
select empno, mgr, ename, mngname, lvl
from emp_hierarchy;

-- 3.2 task 7: changing data cte (updates & deletes in one cte)
create table order_log (
log_id int primary key generated always as identity,
order_id int,
order_cost int,
order_num text,
action_type varchar(1) check (action_type in ('u', 'd')),
log_date timestamptz default now());

with updated_orders as (
update orders
set order_cost = order_cost / 2
where order_cost between 100 and 1000
returning order_id, order_cost, order_num, 'u'::varchar(1) as action_type),
deleted_orders as (
delete from orders
where order_cost < 50
returning order_id, order_cost, order_num, 'd'::varchar(1) as action_type)
insert into order_log (order_id, order_cost, order_num, action_type)
select order_id, order_cost, order_num, action_type from updated_orders
union all
select order_id, order_cost, order_num, action_type from deleted_orders;

select action_type, count(*)
from order_log
group by action_type;