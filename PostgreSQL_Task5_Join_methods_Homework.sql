-- prerequisite setup: creating and populating sample join data tables
drop table if exists labs.stores cascade;
drop table if exists labs.orders cascade;

create table labs.stores (
store_id int primary key,
store_name varchar(50),
max_order_cost numeric
);

create table labs.orders (
order_id int primary key,
store_id int,
order_num varchar(20),
order_cost numeric
);

-- populate stores
insert into labs.stores values (1, 'grocery shop', 800);
insert into labs.stores values (2, 'bakery', 100);
insert into labs.stores values (3, 'manufactured goods', 3000);

-- populate orders with a large volume of random rows for optimizer plans
insert into labs.orders (order_id, store_id, order_num, order_cost)
select 
x, 
floor(random() * 3 + 1)::int, 
'ord_' || x, 
round((random() * 3500)::numeric, 2)
from generate_series(1, 500000) x;

-- refresh database statistics to ensure optimizer plans are realistic
analyze labs.stores;
analyze labs.orders;


-- 1. join methods
-- 1.1 task 1: nested loop join
set enable_hashjoin = off;
set enable_mergejoin = off;
set enable_nestloop = on;

-- benchmark nested loop
explain analyze 
select s.store_name, o.order_num, o.order_cost
from labs.stores s
join labs.orders o on s.store_id = o.store_id
where s.store_id = 1;


-- 1.2 task 2: hash join
set enable_nestloop = off;
set enable_mergejoin = off;
set enable_hashjoin = on;

-- benchmark hash join
explain analyze 
select s.store_name, o.order_num, o.order_cost
from labs.stores s
join labs.orders o on s.store_id = o.store_id;


-- 1.3 task 3: merge join
set enable_nestloop = off;
set enable_hashjoin = off;
set enable_mergejoin = on;

-- benchmark merge join
explain analyze 
select s.store_name, o.order_num, o.order_cost
from labs.stores s
join labs.orders o on s.store_id = o.store_id
order by s.store_id;

-- reset optimization configurations back to system defaults
set enable_nestloop = on;
set enable_hashjoin = on;
set enable_mergejoin = on;


-- 2. join order and lateral join
-- 2.1 task 4: changing join order
-- highlight this query and observe plan mapping 
explain analyze
select s.store_name, o.order_num, o.order_cost
from labs.orders o
join labs.stores s on o.store_id = s.store_id;


-- 2.2 task 5: lateral join
-- highlight this lateral limiting logic
select s.store_name, o_top.order_id, o_top.order_cost
from labs.stores s
cross join lateral (
select o.order_id, o.order_cost
from labs.orders o
where o.store_id = s.store_id and o.order_cost < s.max_order_cost
order by o.order_cost desc
limit 10
) o_top
order by s.store_name, o_top.order_cost desc;


-- 3. ctes
-- 3.1 task 6: recursive cte
-- reuse or ensure the emp table exists from your previous optimizer module
-- query hierarchies from president downwards 
with recursive emp_hierarchy as (
select empno, mgr, ename, null::varchar(20) as mngname, 1 as lvl
from labs.emp
where mgr is null
union all
select e.empno, e.mgr, e.ename, h.ename::varchar(20) as mngname, h.lvl + 1
from labs.emp e
join emp_hierarchy h on e.mgr = h.empno
)
select empno, mgr, ename, mngname, lvl from emp_hierarchy;


-- 3.2 task 7: changing data cte
drop table if exists labs.order_log cascade;

create table labs.order_log (
log_id integer primary key generated always as identity,
order_id integer,
order_cost numeric,
order_num varchar(20)
);

-- insert data via output tracking modification cte
with moved_orders as (
delete from labs.orders
where order_cost > 3400
returning order_id, order_cost, order_num
)
insert into labs.order_log (order_id, order_cost, order_num)
select order_id, order_cost, order_num from moved_orders;

-- verify logs populated
select count(*) from labs.order_log;