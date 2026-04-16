-- TASK 2
-- Create a new user with the username "rentaluser" and 
-- the password "rentalpassword". Give the user the 
-- ability to connect to the database but no other permissions.
create role rentaluser with login password 'rentalpassword';
grant connect on database dvdrental to rentaluser;
-- Successful test: connect as rentaluser
-- (done outside SQL, but note in comments: psql -U rentaluser -d dvdrental)
-- Denied test: revoke and try again
revoke connect on database dvdrental from rentaluser;
-- Expected error when connecting: FATAL: permission denied for database dvdrental
-- Then re-grant to continue



-- Grant "rentaluser" permission allows reading data from the 
-- "customer" table. Сheck to make sure this permission works 
-- correctly: write a SQL query to select all customers
grant select on public.customer to rentaluser;
-- Successful test: should return rows
select * from public.customer limit 5;
-- Denied test: revoke and try again
revoke select on public.customer from rentaluser;
-- Expected error: ERROR: permission denied for table customer



-- Create a new user group called "rental" and add "rentaluser" to the group. 
create role rental;
grant rental to rentaluser;

-- Grant the "rental" group INSERT and UPDATE permissions for the 
-- "rental" table. Insert a new row and update one existing row in 
-- the "rental" table under that role.
grant insert, update on public.rental to rental;
insert into public.rental (rental_id, rental_date, inventory_id, customer_id, return_date, staff_id)
values (99999, current_date, 1, 1, null, 1);
update public.rental set return_date = current_date WHERE rental_id = 1;

-- Revoke the "rental" group's INSERT permission for the "rental" 
-- table. Try to insert new rows into the "rental" table make sure this action is denied.
revoke insert on public.rental from rental;
insert into public.rental (rental_id, rental_date, inventory_id, customer_id, return_date, staff_id)
values (99998, current_date, 1, 1, null, 1);

-- Create a personalized role for any customer already existing in the 
-- dvd_rental database. The name of the role name must be client_{first_name}_{last_name} 
-- (omit curly brackets). The customer's payment and rental history must not be empty. 
select c.customer_id, c.first_name, c.last_name from public.customer c
where exists (select 1 from payment p where p.customer_id = c.customer_id)
and exists (select 1 from rental r where r.customer_id = c.customer_id) limit 1;
create role client_Mary_Smith LOGIN password 'clientpassword';



-- TASK 3
-- Configure that role so that the customer can only access their own data in the "rental" and "payment" tables.
alter table public.rental enable row level security;
alter table public.payment enable row level security;
-- Write a query to make sure this user sees only their own data and one to show zero rows or error
-- As a result you have to demonstrate:
-- access to allowed records 
-- denied access to other users’ records
-- Rental table policy
create policy rental_customer_policy on public.rental
for select to client_Mary_Smith using (customer_id = 1);

-- Payment table policy
create policy payment_customer_policy on public.payment
for select to client_Mary_Smith using (customer_id = 1);

grant select on public.rental to client_Mary_Smith;
grant select on public.payment to client_Mary_Smith;
-- Test
set role client_Mary_Smith;
select * from rental;
select * from payment;
select * from rental where customer_id=2;
-- returned 0 row
set role postgres;
select * from rental where customer_id=2;


















