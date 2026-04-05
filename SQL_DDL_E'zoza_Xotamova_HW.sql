-- database and schema
-- create database auction_house_db;
create schema if not exists auction_house;

-- parent tables first (order matters)
-- if child created before parent → error

create table if not exists auction_house.category (
category_id serial primary key,
category_name varchar(50) not null unique);
-- unique prevents duplicate categories
-- without it: duplicate business meanings


create table if not exists auction_house.location (
location_id serial primary key,
country varchar(40) not null,
city varchar(40) not null,
street varchar(40),
home varchar(20));


create table if not exists auction_house.users (
user_id serial primary key,
email varchar(100) not null unique,
username varchar(50) not null unique,
password_hash varchar(255) not null,
gender varchar(10) check (gender in ('male','female','other')),
-- prevents invalid values
created_at timestamp default current_timestamp
check (created_at > '2000-01-01'),
-- prevents invalid historical dates
location_id int,
foreign key (location_id) references auction_house.location(location_id));
-- fk ensures referenced location exists
-- without fk → invalid references possible


create table if not exists auction_house.employee (
employee_id serial primary key,
user_id int unique,
role varchar(50) not null,
foreign key (user_id) references auction_house.users(user_id));


create table if not exists auction_house.auction (
auction_id serial primary key,
location_id int,
start_time timestamp check (start_time > '2000-01-01'),
end_time timestamp,
foreign key (location_id) references auction_house.location(location_id));


create table if not exists auction_house.products (
product_id serial primary key,
product_name varchar(50) not null,
category_id int,
product_description text,
base_price numeric(10,2) check (base_price >= 0),
-- numeric used instead of float to avoid rounding errors in money
lot_type varchar(20),
seller_id int,
created_at timestamp default current_timestamp,
foreign key (category_id) references auction_house.category(category_id),
foreign key (seller_id) references auction_house.users(user_id));


create table if not exists auction_house.lot (
lot_id serial primary key,
product_id int,
lot_number int not null,
starting_price numeric(10,2) check (starting_price >= 0),
foreign key (product_id) references auction_house.products(product_id));


create table if not exists auction_house.auction_lot (
auction_lot_id serial primary key,
auction_id int not null,
lot_id int not null,
unique (auction_id, lot_id),
foreign key (auction_id) references auction_house.auction(auction_id),
foreign key (lot_id) references auction_house.lot(lot_id));


create table if not exists auction_house.bid (
bid_id serial primary key,
auction_lot_id int not null,
bidder_id int not null,
bid_amount numeric(10,2) check (bid_amount > 0),
bid_total numeric generated always as (bid_amount * 1) stored,
-- generated ensures value is derived automatically
-- prevents manual incorrect values
bid_time timestamp default current_timestamp,
foreign key (auction_lot_id) references auction_house.auction_lot(auction_lot_id),
foreign key (bidder_id) references auction_house.users(user_id));


create table if not exists auction_house.orders (
order_id serial primary key,
auction_lot_id int not null,
winner_id int,
bid_id int not null,
final_price numeric(10,2) check (final_price >= 0),
foreign key (auction_lot_id) references auction_house.auction_lot(auction_lot_id),
foreign key (winner_id) references auction_house.users(user_id),
foreign key (bid_id) references auction_house.bid(bid_id));


create table if not exists auction_house.payment (
payment_id serial primary key,
order_id int,
amount numeric(10,2) check (amount >= 0),
payment_status varchar(20),
paid_at timestamp,
foreign key (order_id) references auction_house.orders(order_id));


create table if not exists auction_house.comment (
comment_id serial primary key,
user_id int not null,
product_id int not null,
comment_text text not null,
created_at timestamp default current_timestamp
check (created_at > '2000-01-01'),
foreign key (user_id) references auction_house.users(user_id),
foreign key (product_id) references auction_house.products(product_id));


create table if not exists auction_house.auction_participants (
auction_id int not null,
user_id int not null,
role varchar(20) not null
check (role in ('bidder','viewer','seller')),
primary key (auction_id, user_id),
foreign key (auction_id) references auction_house.auction(auction_id),
foreign key (user_id) references auction_house.users(user_id));


-- sample data 
-- consistency ensured via fk relationships

insert into auction_house.category (category_name)
values ('electronics'), ('furniture')
on conflict do nothing;

insert into auction_house.location (country, city)
values ('Uzbekistan','Tashkent'), ('Kazakhstan','Almaty')
on conflict do nothing;

insert into auction_house.users (email, username, password_hash, gender, location_id)
values 
('a@mail.com','user1','hash','male',1),
('b@mail.com','user2','hash','female',2)
on conflict do nothing;

insert into auction_house.employee (user_id, role)
values (1,'manager'), (2,'staff')
on conflict do nothing;

insert into auction_house.auction (location_id, start_time)
values (1,current_timestamp), (2,current_timestamp)
on conflict do nothing;

insert into auction_house.products (product_name, category_id, base_price, seller_id)
values ('laptop',1,1000,1), ('chair',2,200,2)
on conflict do nothing;

insert into auction_house.lot (product_id, lot_number, starting_price)
values (1,1,100),(2,2,50)
on conflict do nothing;

insert into auction_house.auction_lot (auction_id, lot_id)
values (1,1),(2,2)
on conflict do nothing;

insert into auction_house.bid (auction_lot_id, bidder_id, bid_amount)
values (1,2,150),(2,1,250)
on conflict do nothing;

insert into auction_house.orders (auction_lot_id, winner_id, bid_id, final_price)
values (1,2,1,150),(2,1,2,250)
on conflict do nothing;

insert into auction_house.payment (order_id, amount, payment_status)
values (1,150,'paid'),(2,250,'pending')
on conflict do nothing;

insert into auction_house.comment (user_id, product_id, comment_text)
values (1,1,'good'),(2,2,'ok')
on conflict do nothing;

insert into auction_house.auction_participants (auction_id, user_id, role)
values (1,1,'bidder'),(2,2,'seller')
on conflict do nothing;

-- add record_ts to all tables

alter table auction_house.category add column if not exists record_ts date default current_date not null;
alter table auction_house.location add column if not exists record_ts date default current_date not null;
alter table auction_house.users add column if not exists record_ts date default current_date not null;
alter table auction_house.employee add column if not exists record_ts date default current_date not null;
alter table auction_house.auction add column if not exists record_ts date default current_date not null;
alter table auction_house.products add column if not exists record_ts date default current_date not null;
alter table auction_house.lot add column if not exists record_ts date default current_date not null;
alter table auction_house.auction_lot add column if not exists record_ts date default current_date not null;
alter table auction_house.bid add column if not exists record_ts date default current_date not null;
alter table auction_house.orders add column if not exists record_ts date default current_date not null;
alter table auction_house.payment add column if not exists record_ts date default current_date not null;
alter table auction_house.comment add column if not exists record_ts date default current_date not null;
alter table auction_house.auction_participants add column if not exists record_ts date default current_date not null;

-- ensure existing rows are updated
update auction_house.category set record_ts = current_date where record_ts is null;
update auction_house.location set record_ts = current_date where record_ts is null;
update auction_house.users set record_ts = current_date where record_ts is null;
update auction_house.employee set record_ts = current_date where record_ts is null;
update auction_house.auction set record_ts = current_date where record_ts is null;
update auction_house.products set record_ts = current_date where record_ts is null;
update auction_house.lot set record_ts = current_date where record_ts is null;
update auction_house.auction_lot set record_ts = current_date where record_ts is null;
update auction_house.bid set record_ts = current_date where record_ts is null;
update auction_house.orders set record_ts = current_date where record_ts is null;
update auction_house.payment set record_ts = current_date where record_ts is null;
update auction_house.comment set record_ts = current_date where record_ts is null;
update auction_house.auction_participants set record_ts = current_date where record_ts is null;