-- Task 1. Create a view 
create schema if not exists core;
create or replace view core.sales_revenue_by_category_qtr as
select c.name as category_name, sum(p.amount) as total_revenue
from payment p
inner join rental r on r.rental_id = p.rental_id
inner join inventory i on i.inventory_id = r.inventory_id
inner join film f on f.film_id = i.film_id
inner join film_category fc on fc.film_id = f.film_id
inner join category c on c.category_id = fc.category_id
where r.rental_date >= date_trunc('quarter', current_date)
and r.rental_date < date_trunc('quarter', current_date) + interval '3 months'
group by c.name;
/*
Current quarter:
date_trunc('quarter', current_date)
gives first day of current quarter

Current year:
date_trunc('year', current_date)

Revenue calculation:
sum(payment.amount)

Only categories with sales:
INNER JOIN ensures only categories with matching payments appear

Zero-sales categories excluded:
because we join through payment → no payment = no row

dvd_rental dataset is old (2005–2007),
so current_date will not match existing data.
*/
select * from core.sales_revenue_by_category_qtr;

-- Provide example of data that should NOT appear
-- Categories with no rentals in quarter
-- Categories with films but no payments
-- Categories outside current quarter


-- Task 2. Create a query language functions
create or replace function core.get_sales_revenue_by_category_qtr(p_date date)
returns table (
    category_name text,
    total_revenue numeric
)
language sql
as $$
select c.name, sum(p.amount) from payment p
inner join rental r on r.rental_id = p.rental_id
inner join inventory i on i.inventory_id = r.inventory_id
inner join film f on f.film_id = i.film_id
inner join film_category fc on fc.film_id = f.film_id
inner join category c on c.category_id = fc.category_id
where r.rental_date >= date_trunc('quarter', p_date)
and r.rental_date < date_trunc('quarter', p_date) + interval '3 months'
group by c.name;
$$;
/*
Parameter allows testing and flexibility 
Quarter derived from input date
Invalid input:
NULL returns empty set
No data:
returns empty result (safe behavior)
*/

-- Test
-- Valid
select * from core.get_sales_revenue_by_category_qtr('2005-05-15');
-- Edge
select * from core.get_sales_revenue_by_category_qtr(null);


-- Task 3. Create procedure language functions
create or replace function core.most_popular_films_by_countries(p_countries text[])
returns table (
country text,
film_title text,
rental_count bigint)
language plpgsql
as $$
begin
return query
select * from (select co.country, f.title, count(*) as rental_count, dense_rank() over (partition by co.country order by count(*) desc) as rnk
from rental r
join customer cu on cu.customer_id = r.customer_id
join address a on a.address_id = cu.address_id
join city ci on ci.city_id = a.city_id
join country co on co.country_id = ci.country_id
join inventory i on i.inventory_id = r.inventory_id
join film f on f.film_id = i.film_id
where co.country = any(p_countries)
group by co.country, f.title) t
where rnk = 1;
end;
$$;
/*
Tie handling: returns ALL films with same max count (dense rank)
No data: country will not appear
*/

-- Test
-- Valid
select * from core.most_popular_films_by_countries(array['United States']);
-- Edge
select * from core.most_popular_films_by_countries(array['Nonexistent']);


-- Task 4. Create procedure language functions
create or replace function core.films_in_stock_by_title(p_pattern text)
returns table (
row_num bigint,
film_title text,
available_count bigint)
language plpgsql
as $$
begin
return query
select row_number() over(), f.title, count(i.inventory_id)
from film f inner join inventory i on i.film_id = f.film_id
left join rental r on r.inventory_id = i.inventory_id 
and r.return_date is null where f.title ilike p_pattern
and r.rental_id is null
group by f.title;
end;
$$;
/*
Pattern matching: like '%love%'
% wildcard 

Performance:
Filtering applied early on film.title
Indexes on title improve speed

Case sensitivity:
ILIKE used → case-insensitive

Multiple matches:
All returned with row_number()

No matches:
Return empty result
*/

-- Test
-- Valid
select * from core.films_in_stock_by_title('%love%');
-- Edge
select * from core.films_in_stock_by_title('%zzzz%');


-- Task 5. Create procedure language functions
create or replace function core.new_movie(
p_title text,
p_language text default 'Klingon',
p_release_year int default extract(year from current_date))
returns void
language plpgsql
as $$
declare v_lang_id int;
begin
if exists (select 1 from film where title = p_title) then
raise exception 'Movie already exists: %', p_title;
end if;
select language_id into v_lang_id
from language
where name = p_language;
if v_lang_id is null then
raise exception 'Language does not exist: %', p_language;
end if;
insert into film (title, rental_rate, rental_duration, replacement_cost, release_year, language_id)
values (p_title, 4.99, 3, 19.99, p_release_year, v_lang_id);
exception
when others then
raise exception 'Insert failed: %', sqlerrm;
end;
$$;

/*
ID generated automatically (serial)
Duplicate check → prevents dirty data
Language validation → referential integrity
Exception handling → production-safe
*/

-- Test
-- Valid
select core.new_movie('My New Film');
-- Edge
select core.new_movie('ACADEMY DINOSAUR');
