-- TASK 1

-- Choose your real top-3 favorite movies 
-- (released in different years, belong to different genres) 
-- and add them to the 'film' table 
select column_name, is_nullable
from information_schema.columns
where table_name = 'film';

select * from public.language;

begin;
insert into public.film(title, language_id, rental_duration, rental_rate, last_update)
values
('Iron Man', 1, 7, 4.99, current_date),
('Avengers: Infinity war', 1, 14, 9.99, current_date),
('Avengers: Endgame', 1, 21, 19.99, current_date)
returning film_id;
commit;


-- Add the real actors who play leading roles in 
-- your favorite movies to the 'actor' and 'film_actor' tables
begin;
insert into public.actor (first_name, last_name, last_update)
select 'Robert', 'Downey', current_date
where not exists (
    select 1 from public.actor 
    where first_name='Robert' and last_name='Downey'
)
returning actor_id;

insert into public.actor (first_name, last_name, last_update)
select 'Leslie', 'Bibb', current_date
where not exists (
    select 1 from public.actor 
    where first_name='Leslie' and last_name='Bibb'
)
returning actor_id;

insert into public.actor (first_name, last_name, last_update)
select 'Mark', 'Rufallo', current_date
where not exists (
    select 1 from public.actor 
    where first_name='Mark' and last_name='Rufallo'
)
returning actor_id;

insert into public.actor (first_name, last_name, last_update)
select 'Chris', 'Hemsworth', current_date
where not exists (
    select 1 from public.actor 
    where first_name='Chris' and last_name='Hemsworth'
)
returning actor_id;

insert into public.actor (first_name, last_name, last_update)
select 'Chris', 'Evans', current_date
where not exists (
    select 1 from public.actor 
    where first_name='Chris' and last_name='Evans'
)
returning actor_id;

insert into public.actor (first_name, last_name, last_update)
select 'Scarlett', 'Johansson', current_date
where not exists (
    select 1 from public.actor 
    where first_name='Scarlett' and last_name='Johansson'
)
returning actor_id;
commit;

begin;
insert into public.film_actor (actor_id, film_id, last_update)
select a.actor_id, f.film_id, current_date
from public.actor a
inner join public.film f on f.title = 'Iron Man'
where a.first_name = 'Robert'
  and a.last_name = 'Downey'
and not exists (
select 1 from public.film_actor fa
where fa.actor_id = a.actor_id
  and fa.film_id = f.film_id
)
returning *;

insert into public.film_actor(actor_id, film_id, last_update)
select a.actor_id, f.film_id, current_date
from public.actor a inner join public.film f
on f.title='Iron Man'
where a.first_name='Leslie'
and last_name='Bibb'
and not exists (
select 1 from public.film_actor fa
where fa.actor_id=a.actor_id and
fa.film_id=f.film_id
)
returning *;

insert into public.film_actor(actor_id, film_id, last_update)
select a.actor_id, f.film_id, current_date
from public.actor a inner join public.film f
on f.title='Avengers: Infinity war'
where a.first_name='Chris'
and last_name='Hemsworth'
and not exists (
select 1 from public.film_actor fa
where fa.actor_id=a.actor_id and
fa.film_id=f.film_id
)
returning *;

insert into public.film_actor(actor_id, film_id, last_update)
select a.actor_id, f.film_id, current_date
from public.actor a inner join public.film f
on f.title='Avengers: Infinity war'
where a.first_name='Chris'
and last_name='Evans'
and not exists (
select 1 from public.film_actor fa
where fa.actor_id=a.actor_id and
fa.film_id=f.film_id
)
returning *;

insert into public.film_actor(actor_id, film_id, last_update)
select a.actor_id, f.film_id, current_date
from public.actor a inner join public.film f
on f.title='Avengers: Endgame'
where a.first_name='Scarlett'
and last_name='Johansson'
and not exists (
select 1 from public.film_actor fa
where fa.actor_id=a.actor_id and
fa.film_id=f.film_id
)
returning *;

insert into public.film_actor(actor_id, film_id, last_update)
select a.actor_id, f.film_id, current_date
from public.actor a inner join public.film f
on f.title='Avengers: Endgame'
where a.first_name='Mark'
and last_name='Rufallo'
and not exists (
select 1 from public.film_actor fa
where fa.actor_id=a.actor_id and
fa.film_id=f.film_id
)
returning *;
commit;

-- Add your favorite movies to any store's inventory.
begin;
insert into public.inventory (film_id, store_id, last_update)
select f.film_id, s.store_id, current_date
from public.film f
cross join public.store s
where f.title = 'Iron Man'
and s.store_id = 1
and not exists (
    select 1 from public.inventory i
    where i.film_id = f.film_id
      and i.store_id = s.store_id
)
returning inventory_id;

insert into public.inventory (film_id, store_id, last_update)
select f.film_id, s.store_id, current_date
from public.film f
cross join public.store s
where f.title = 'Avengers: Infinity war'
and s.store_id = 1
and not exists (
    select 1 from public.inventory i
    where i.film_id = f.film_id
      and i.store_id = s.store_id
)
returning inventory_id;

insert into public.inventory (film_id, store_id, last_update)
select f.film_id, s.store_id, current_date
from public.film f
cross join public.store s
where f.title = 'Avengers: Endgame'
and s.store_id = 1
and not exists (
    select 1 from public.inventory i
    where i.film_id = f.film_id
      and i.store_id = s.store_id
)
returning inventory_id;
commit;


-- Alter any existing customer in the database with at least 
-- 43 rental and 43 payment records. Change their personal 
-- data to yours (first name, last name, address, etc.
begin;
update public.customer c
set first_name = 'Ezoza',
last_name = 'Xotamova',
email = 'ezoza@gmail.com',
address_id = (select address_id from public.address limit 1),
last_update = current_date
where c.customer_id = (
select customer_id
from public.rental
group by customer_id
having count(*) >= 43
limit 1
)
returning customer_id;
commit;


-- Remove any records related to you (as a customer) from all tables except 'Customer' and 'Inventory'
begin;
select * from public.payment where customer_id = 87;
select * from public.rental where customer_id = 87
delete from public.payment where customer_id = 87;
delete from public.rental where customer_id = 87;
commit;


-- Rent you favorite movies from the store they are in and pay for them
begin;
with new_rental as (
insert into public.rental (rental_date, inventory_id, customer_id, staff_id, last_update)
select now(), i.inventory_id, c.customer_id, 1, current_date
from public.inventory i
inner join public.film f on f.film_id = i.film_id
inner join public.customer c on c.first_name = 'Ezoza'
where f.title = 'Iron Man'
limit 1
returning rental_id, customer_id
)
insert into public.payment (customer_id, staff_id, rental_id, amount, payment_date)
select nr.customer_id, 1, nr.rental_id, 4.99, DATE '2017-01-10'
from new_rental nr
returning *;
commit;

-- Separate transaction ensures atomicity
-- If failure happens entire block rolls back
-- Prevents partial data corruption
-- Referential integrity preserved because:
-- parent rows inserted before child
-- Rollback affects only current transaction
