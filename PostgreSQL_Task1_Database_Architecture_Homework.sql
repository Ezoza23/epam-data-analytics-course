-- task 1
create database test_db;

SELECT d.oid, d.datname, d.datistemplate, d.datallowconn, t.spcname
FROM pg_database d
JOIN pg_tablespace t ON t.oid = d.dattablespace;

create tablespace mytablespace location 'C:/Program Files/PostgreSQL/18/data/tblspc_test/';

select * from pg_tablespace;
select pg_terminate_backend(pid) 
from pg_stat_activity 
where datname = 'test_db' and pid <> pg_backend_pid();
alter database test_db set tablespace mytablespace;

SELECT d.oid, d.datname, d.datistemplate, d.datallowconn, t.spcname
FROM pg_database d
JOIN pg_tablespace t ON t.oid = d.dattablespace;


-- task 2
create schema if not exists labs;

drop table if exists labs.person;

create table labs.person (
id integer not null,
name varchar(15)
);

select schemaname, tablename from pg_tables
where tablename = 'person';

-- task 3
insert into labs.person values (1, 'bob');
insert into labs.person values (2, 'alice');
insert into labs.person values (3, 'robert');

show search_path;

set search_path to labs, public;

insert into person values (4, 'john');


-- task 4
create extension if not exists pageinspect;

select p.id, p.name, p.ctid, p.xmin, p.xmax from person p;

select t_xmin, t_xmax, t_ctid,
tuple_data_split('labs.person'::regclass, t_data, t_infomask, t_infomask2, t_bits)
from heap_page_items(get_raw_page('labs.person', 0));




-- MVCC
update person set name = 'alex' where id = 2;
delete from person where id = 3;
insert into person values (999, 'test');
delete from person where id = 999;
select p.id, p.name, p.ctid, p.xmin, p.xmax from person p;
select t_xmin, t_xmax, t_ctid,
tuple_data_split('labs.person'::regclass, t_data, t_infomask, t_infomask2, t_bits)
from heap_page_items(get_raw_page('labs.person', 0));

-- task 5
-- part 1: standard vacuum
vacuum labs.person;

select t_xmin, t_xmax, t_ctid,
tuple_data_split('labs.person'::regclass, t_data, t_infomask, t_infomask2, t_bits)
from heap_page_items(get_raw_page('labs.person', 0));

-- part 2: insert a new row
insert into person values (5, 'sarah');

select t_xmin, t_xmax, t_ctid,
tuple_data_split('labs.person'::regclass, t_data, t_infomask, t_infomask2, t_bits)
from heap_page_items(get_raw_page('labs.person', 0));

-- part 3: full vacuum
vacuum full labs.person;

select t_xmin, t_xmax, t_ctid,
tuple_data_split('labs.person'::regclass, t_data, t_infomask, t_infomask2, t_bits)
from heap_page_items(get_raw_page('labs.person', 0));