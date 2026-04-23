-- database & schema
create database museum_db;
create schema museum;

-- parent tables
create table museum.category (
category_id serial primary key,
name varchar(100) not null unique );

create table museum.storage_facility (
storage_id serial primary key,
name varchar(100) not null,
location varchar(150) not null);

create table museum.museum_room (
room_id serial primary key,
name varchar(100) not null,
floor_number int not null);

create table museum.employee (
employee_id serial primary key,
full_name varchar(150) not null,
role varchar(50) not null);

create table museum.visitor (
visitor_id serial primary key,
full_name varchar(150) not null,
email varchar(150) unique);


-- child tables
create table museum.collection_item (
item_id serial primary key,
name varchar(150) not null,
description text,
category_id int not null,
storage_id int not null,
foreign key (category_id) references museum.category(category_id),
foreign key (storage_id) references museum.storage_facility(storage_id));

create table museum.exhibition (
exhibition_id serial primary key,
title varchar(150) not null,
start_date date not null,
end_date date,
duration_days int generated always as (end_date - start_date) stored, -- auto calculated duration
room_id int not null,
employee_id int not null,
foreign key (room_id) references museum.museum_room(room_id),
foreign key (employee_id) references museum.employee(employee_id));

create table museum.collection_item_exhibition (
item_id int not null,
exhibition_id int not null,
primary key (item_id, exhibition_id),
foreign key (item_id) references museum.collection_item(item_id),
foreign key (exhibition_id) references museum.exhibition(exhibition_id));

create table museum.ticket (
ticket_id serial primary key,
visitor_id int not null,
exhibition_id int not null,
purchase_date date default current_date,
price numeric(10,2) not null,
foreign key (visitor_id) references museum.visitor(visitor_id),
foreign key (exhibition_id) references museum.exhibition(exhibition_id));

create table museum.payment_transaction (
transaction_id serial primary key,
ticket_id int not null unique,
payment_method varchar(30) not null,
amount numeric(10,2) not null,
payment_status varchar(20) not null,
payment_date date default current_date,
foreign key (ticket_id) references museum.ticket(ticket_id));


-- constraints 
alter table museum.museum_room
add constraint chk_floor_non_negative
check (floor_number >= 0);

alter table museum.employee
add constraint chk_employee_role
check (role in ('curator', 'manager', 'staff'));

alter table museum.exhibition
add constraint chk_exhibition_start_date
check (start_date >= date '2026-01-01');

alter table museum.ticket
add constraint chk_ticket_price
check (price >= 0);

alter table museum.payment_transaction
add constraint chk_transaction_amount
check (amount >= 0);

alter table museum.payment_transaction
add constraint chk_payment_method
check (payment_method in ('card', 'cash', 'online'));

alter table museum.payment_transaction
add constraint chk_payment_status
check (payment_status in ('paid', 'pending', 'failed'));


-- sample data
insert into museum.category (name) values
('painting'), ('sculpture'), ('artifact'),
('photograph'), ('document'), ('jewelry');

insert into museum.storage_facility (name, location) values
('main storage','basement a'),
('cold storage','basement b'),
('archive room','floor 1'),
('secure vault','floor 2'),
('west storage','west wing'),
('east storage','east wing');

insert into museum.museum_room (name, floor_number) values
('renaissance hall',1),
('modern art room',2),
('history gallery',1),
('science wing',3),
('photography room',2),
('special exhibit hall',4);

insert into museum.employee (full_name, role) values
('ali karimov','curator'),
('sara johnson','manager'),
('john smith','staff'),
('lola akhmedova','curator'),
('mike brown','staff'),
('emma davis','manager');

insert into museum.visitor (full_name, email) values
('david lee','david@example.com'),
('anna white','anna@example.com'),
('tom hardy','tom@example.com'),
('nina black','nina@example.com'),
('chris green','chris@example.com'),
('olivia stone','olivia@example.com');

insert into museum.collection_item (name, description, category_id, storage_id) values
('mona lisa copy','replica painting',1,1),
('ancient vase','greek artifact',3,2),
('stone statue','roman sculpture',2,4),
('old map','historical document',5,3),
('diamond crown','royal jewelry',6,4),
('war photo','historic photograph',4,6);

insert into museum.exhibition (title, start_date, end_date, room_id, employee_id) values
('renaissance wonders', current_date - interval '80 days', current_date - interval '70 days', 1, 1),
('modern vision', current_date - interval '60 days', current_date - interval '50 days', 2, 2),
('ancient history', current_date - interval '40 days', current_date - interval '30 days', 3, 4),
('future science', current_date - interval '25 days', current_date - interval '15 days', 4, 6),
('captured moments', current_date - interval '10 days', current_date - interval '5 days', 5, 1),
('royal treasures', current_date - interval '3 days', current_date + interval '7 days', 6, 2);

insert into museum.collection_item_exhibition values
(1,1),(2,2),(3,3),(4,4),(5,6),(6,5);

insert into museum.ticket (visitor_id, exhibition_id, price) values
(1,1,25.00),(2,2,30.00),(3,3,20.00),
(4,4,15.00),(5,5,18.00),(6,6,40.00);

insert into museum.payment_transaction (ticket_id, payment_method, amount, payment_status) values
(1,'card',25.00,'paid'),
(2,'cash',30.00,'paid'),
(3,'online',20.00,'pending'),
(4,'card',15.00,'paid'),
(5,'cash',18.00,'failed'),
(6,'online',40.00,'paid');


-- function 1: safe update 
create or replace function museum.update_collection_item(
p_item_id int,
p_column_name text,
p_new_value text)
returns void
language plpgsql
as
$$
begin
if p_column_name not in ('name', 'description') then
raise exception 'invalid column name';
end if;

execute format(
'update museum.collection_item set %i = %L where item_id = %L',
p_column_name,
p_new_value,
p_item_id);
end;
$$;


-- function 2: insert transaction
create or replace function museum.add_payment_transaction(
p_ticket_id int,
p_payment_method varchar,
p_amount numeric,
p_payment_status varchar,
p_payment_date date default current_date)
returns void
language plpgsql
as
$$
begin
insert into museum.payment_transaction (
ticket_id, payment_method, amount, payment_status, payment_date
)
values (
p_ticket_id, p_payment_method, p_amount, p_payment_status, p_payment_date
);

raise notice 'transaction inserted successfully';
end;
$$;


-- view: latest quarter analytics 
create or replace view museum.quarterly_exhibition_analytics as
with latest as (
select date_trunc('quarter', max(start_date)) as q_start
from museum.exhibition
)
select
e.title as exhibition_title,
count(distinct t.ticket_id) as tickets_sold,
sum(pt.amount) as total_revenue,
avg(t.price) as avg_ticket_price,
count(case when pt.payment_status = 'paid' then 1 end) as successful_payments
from museum.exhibition e
join museum.ticket t on e.exhibition_id = t.exhibition_id
join museum.payment_transaction pt on t.ticket_id = pt.ticket_id
join latest l on e.start_date >= l.q_start
group by e.title;


-- role: read-only manager 
create role manager_role
with login password 'strong_password'
nosuperuser nocreatedb nocreaterole;

grant usage on schema museum to manager_role;
grant select on all tables in schema museum to manager_role;

alter default privileges in schema museum
grant select on tables to manager_role;