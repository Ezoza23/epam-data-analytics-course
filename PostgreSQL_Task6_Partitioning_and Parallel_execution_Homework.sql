-- task 1: use inheritance partitioning
drop table if exists labs.sales_info cascade;
create table labs.sales_info (
id integer,
category varchar(1),
ischeck boolean,
eventdate date);

-- create 4-5 child partition tables
drop table if exists labs.sales_info_2020 cascade;
create table labs.sales_info_2020 (check (eventdate >= '2020-01-01' and eventdate < '2021-01-01')) inherits (labs.sales_info);

drop table if exists labs.sales_info_2021 cascade;
create table labs.sales_info_2021 (check (eventdate >= '2021-01-01' and eventdate < '2022-01-01')) inherits (labs.sales_info);

drop table if exists labs.sales_info_2022 cascade;
create table labs.sales_info_2022 (check (eventdate >= '2022-01-01' and eventdate < '2023-01-01')) inherits (labs.sales_info);

drop table if exists labs.sales_info_2023 cascade;
create table labs.sales_info_2023 (check (eventdate >= '2023-01-01' and eventdate < '2024-01-01')) inherits (labs.sales_info);

drop table if exists labs.sales_info_2024 cascade;
create table labs.sales_info_2024 (check (eventdate >= '2024-01-01' and eventdate < '2025-01-01')) inherits (labs.sales_info);

-- create routing partition function
create or replace function labs.partition_sales_info() returns trigger as '
begin
if (new.eventdate >= ''2020-01-01'' and new.eventdate < ''2021-01-01'') then
insert into labs.sales_info_2020 values (new.*);
elseif (new.eventdate >= ''2021-01-01'' and new.eventdate < ''2022-01-01'') then
insert into labs.sales_info_2021 values (new.*);
elseif (new.eventdate >= ''2022-01-01'' and new.eventdate < ''2023-01-01'') then
insert into labs.sales_info_2022 values (new.*);
elseif (new.eventdate >= ''2023-01-01'' and new.eventdate < ''2024-01-01'') then
insert into labs.sales_info_2023 values (new.*);
elseif (new.eventdate >= ''2024-01-01'' and new.eventdate < ''2025-01-01'') then
insert into labs.sales_info_2024 values (new.*);
else
raise exception ''date out of partition ranges'';
end if;
return null;
end;
' language plpgsql;

-- create routing insert trigger
create trigger partition_sales_info_trigger
before insert on labs.sales_info
for each row execute procedure labs.partition_sales_info();

-- insert test data into inheritance hierarchy
insert into labs.sales_info (id, category, ischeck, eventdate)
select 
id,
('{"a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k"}'::text[])[floor(random() * 11 + 1)::integer] as category,
(random() < 0.5) as ischeck,
('2020-01-01'::date + (random() * 1825)::integer) as eventdate
from generate_series(1, 1000000) id;

-- update query to verify partition table migration logic
update labs.sales_info set eventdate = '2024-06-15' where id = 500;

-- create and populate the simple table without partitioning
drop table if exists labs.sales_info_simple cascade;
create table labs.sales_info_simple (
id integer,
category varchar(1),
ischeck boolean,
eventdate date);

insert into labs.sales_info_simple select * from labs.sales_info;

-- queries to compare plans between inheritance and simple tables
explain analyze select * from labs.sales_info;
explain analyze select * from labs.sales_info_simple;

explain analyze select * from labs.sales_info where eventdate between '2022-01-01' and '2022-12-31';
explain analyze select * from labs.sales_info_simple where eventdate between '2022-01-01' and '2022-12-31';

explain analyze select * from labs.sales_info where eventdate = '2023-05-20';
explain analyze select * from labs.sales_info_simple where eventdate = '2023-05-20';

explain analyze select count(*) from labs.sales_info;
explain analyze select count(*) from labs.sales_info_simple;

explain analyze select count(*) from labs.sales_info where eventdate between '2021-01-01' and '2021-12-31';
explain analyze select count(*) from labs.sales_info_simple where eventdate between '2021-01-01' and '2021-12-31';

-- drop oldest partition
drop table if exists labs.sales_info_2020 cascade;

-- attach a new partition table structure for the future
create table labs.sales_info_3000 (
check (eventdate >= '3000-01-01' and eventdate < '3001-01-01')) inherits (labs.sales_info);


-- task 2: declarative partitioning (composite range and list)
drop table if exists labs.sales_info_dp cascade;
create table labs.sales_info_dp (
id integer,
category varchar(1),
ischeck boolean,
eventdate date) partition by range (eventdate);

-- create range partitions (by year) which are sub-partitioned by list on category
create table labs.sales_info_dp_2020 partition of labs.sales_info_dp for values from ('2020-01-01') to ('2021-01-01') partition by list (category);
create table labs.sales_info_dp_2021 partition of labs.sales_info_dp for values from ('2021-01-01') to ('2022-01-01') partition by list (category);
create table labs.sales_info_dp_2022 partition of labs.sales_info_dp for values from ('2022-01-01') to ('2023-01-01') partition by list (category);
create table labs.sales_info_dp_2023 partition of labs.sales_info_dp for values from ('2023-01-01') to ('2024-01-01') partition by list (category);
create table labs.sales_info_dp_2024 partition of labs.sales_info_dp for values from ('2024-01-01') to ('2025-01-01') partition by list (category);

-- attach composite list partitions (2 specific sets, 1 default) to one of the range years (2020)
create table labs.sales_info_dp_2020_ae partition of labs.sales_info_dp_2020 for values in ('a','b','c','d','e');
create table labs.sales_info_dp_2020_fj partition of labs.sales_info_dp_2020 for values in ('f','g','h','i','j');
create table labs.sales_info_dp_2020_default partition of labs.sales_info_dp_2020 default;

-- attach composite list partitions to remaining range partitions to prevent insert routing exceptions
create table labs.sales_info_dp_2021_ae partition of labs.sales_info_dp_2021 for values in ('a','b','c','d','e');
create table labs.sales_info_dp_2021_fj partition of labs.sales_info_dp_2021 for values in ('f','g','h','i','j');
create table labs.sales_info_dp_2021_default partition of labs.sales_info_dp_2021 default;

create table labs.sales_info_dp_2022_ae partition of labs.sales_info_dp_2022 for values in ('a','b','c','d','e');
create table labs.sales_info_dp_2022_fj partition of labs.sales_info_dp_2022 for values in ('f','g','h','i','j');
create table labs.sales_info_dp_2022_default partition of labs.sales_info_dp_2022 default;

create table labs.sales_info_dp_2023_ae partition of labs.sales_info_dp_2023 for values in ('a','b','c','d','e');
create table labs.sales_info_dp_2023_fj partition of labs.sales_info_dp_2023 for values in ('f','g','h','i','j');
create table labs.sales_info_dp_2023_default partition of labs.sales_info_dp_2023 default;

create table labs.sales_info_dp_2024_ae partition of labs.sales_info_dp_2024 for values in ('a','b','c','d','e');
create table labs.sales_info_dp_2024_fj partition of labs.sales_info_dp_2024 for values in ('f','g','h','i','j');
create table labs.sales_info_dp_2024_default partition of labs.sales_info_dp_2024 default;

-- populate declarative composite structure
insert into labs.sales_info_dp (id, category, ischeck, eventdate)
select 
id,
('{"a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k"}'::text[])[floor(random() * 11 + 1)::integer] as category,
(random() < 0.5) as ischeck,
('2020-01-01'::date + (random() * 1825)::integer) as eventdate
from generate_series(1, 1000000) id;

-- update some rows to test cross-partition routing
update labs.sales_info_dp set category = 'k' where id = 1200;

-- queries to compare plans between declarative and simple tables 
explain analyze select * from labs.sales_info_dp;
explain analyze select * from labs.sales_info_dp where eventdate between '2022-01-01' and '2022-12-31';
explain analyze select * from labs.sales_info_dp where eventdate = '2023-05-20';
explain analyze select * from labs.sales_info_dp where category = 'a';
explain analyze select * from labs.sales_info_dp where category in ('a', 'b', 'c');
explain analyze select * from labs.sales_info_dp where category in ('a', 'b') and eventdate = '2020-04-12';
explain analyze select count(*) from labs.sales_info_dp;
explain analyze select count(*) from labs.sales_info_dp where eventdate between '2021-01-01' and '2021-12-31';

-- split one list partition for 2020 year range (a,b,c,d,e) into two separate tables
-- step 1: detach the partition
alter table labs.sales_info_dp_2020 detach partition labs.sales_info_dp_2020_ae;

-- step 2: create split partitions and populate them
create table labs.sales_info_dp_2020_abc partition of labs.sales_info_dp_2020 for values in ('a','b','c');
create table labs.sales_info_dp_2020_de partition of labs.sales_info_dp_2020 for values in ('d','e');

insert into labs.sales_info_dp_2020 select * from labs.sales_info_dp_2020_ae;

-- step 3: return partition structure back (revert split) 
drop table if exists labs.sales_info_dp_2020_abc cascade;
drop table if exists labs.sales_info_dp_2020_de cascade;
alter table labs.sales_info_dp_2020 attach partition labs.sales_info_dp_2020_ae for values in ('a','b','c','d','e');


-- task 3: use parallel querying
-- configure multi-core parallel execution workers
set max_parallel_workers_per_gather = 4;

-- compare execution plans on queries 
explain analyze select * from labs.sales_info;
explain analyze select * from labs.sales_info_dp;
explain analyze select * from labs.sales_info_simple;

explain analyze select * from labs.sales_info order by eventdate;
explain analyze select * from labs.sales_info_dp order by eventdate;
explain analyze select * from labs.sales_info_simple order by eventdate;

explain analyze select count(*) from labs.sales_info;
explain analyze select count(*) from labs.sales_info_dp;
explain analyze select count(*) from labs.sales_info_simple;

explain analyze select * from labs.sales_info where eventdate between '2022-01-01' and '2023-12-31';
explain analyze select * from labs.sales_info_dp where eventdate between '2022-01-01' and '2023-12-31';
explain analyze select * from labs.sales_info_simple where eventdate between '2022-01-01' and '2023-12-31';

explain analyze select category, count(*) from labs.sales_info group by category;
explain analyze select category, count(*) from labs.sales_info_dp group by category;
explain analyze select category, count(*) from labs.sales_info_simple group by category;

explain analyze select count(*) 
from labs.sales_info s 
join labs.sales_info_dp d on s.id = d.id 
where s.eventdate = '2023-04-15';

-- create partition index strategies to see how parallel paths change
create index idx_sales_info_dp_date on labs.sales_info_dp(eventdate);
explain analyze select * from labs.sales_info_dp where eventdate between '2022-01-01' and '2022-12-31';