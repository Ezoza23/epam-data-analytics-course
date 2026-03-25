-- Part 1

-- Task 1
-- The marketing team needs a list of animation 
-- movies between 2017 and 2019 to promote family-friendly 
-- content in an upcoming season in stores. Show all animation 
-- movies released during this period with rate more than 1, sorted alphabetically

-- Join
-- Logical complexity: Low (direct relationship traversal)
-- Resource usage: Optimal (query planner handles joins efficiently with indexes)
-- Readability: Medium (can become messy with multiple joins)
-- Performance: Best for this task because no intermediate structure is needed
-- Limitation: Harder to maintain if logic grows
-- Verdict: Most optimal for this task due to simplicity and direct filtering
select title, release_year, rental_rate, name 
from public.film f inner join 
public.film_category fc on f.film_id=fc.film_id
inner join 
public.category c on c.category_id=fc.category_id
where 
release_year>=2017 and release_year<=2019 
and name='Animation' 
and rental_rate>1
order by title;

-- CTE
-- Logical complexity: Medium (separates category filtering step)
-- Resource usage: Slightly higher (CTE may be materialized depending on DB engine)
-- Readability: High (clear separation of logic)
-- Performance: Slightly worse than JOIN for simple queries
-- Limitation: Overkill for small datasets and simple filters
-- Verdict: Good for readability, but not the most efficient here
with temp_table as(
select film_id, name 
from public.film_category fc
inner join 
public.category c on fc.category_id=c.category_id
where name='Animation')

select title, release_year, rental_rate, name
from public.film f inner join 
temp_table fc on f.film_id=fc.film_id
where 
release_year>=2017 and release_year<=2019 
and name='Animation' 
and rental_rate>1
order by title;

-- Subquery
-- Logical complexity: Medium–High (nested filtering logic)
-- Resource usage: Potentially higher (subquery result set evaluated first)
-- Readability: Lower (harder to trace logic)
-- Performance: Can degrade if subquery returns large dataset
-- Limitation: Less maintainable and harder to debug
-- Verdict: Least optimal for this task
select title, release_year, rental_rate 
from public.film 
where public.film_id in 
(select film_id from 
public.film_category fc inner join public.category c 
on fc.category_id=c.category_id 
where name='Animation')
and release_year>=2017 and release_year<=2019 
and rental_rate>1 order by title;.
-- inner join is used only films that have a category assigned will be included 

-- I would use JOIN approach because the task is 
-- simple and requires direct filtering across 
-- related tables, making JOIN the most efficient 
-- and performant option without unnecessary intermediate steps.


-- Task 2
-- The finance department requires a report on store performance to assess 
-- profitability and plan resource allocation for stores after March 2017. 
-- Calculate the revenue earned by each rental store after March 2017 
-- (since April) (include columns: address and address2 – as one column, revenue)

-- Join
-- Logical complexity: Medium (multiple joins across transactional tables)
-- Resource usage: Efficient (aggregation performed in one pass)
-- Readability: Medium (long join chain)
-- Performance: Optimal due to direct aggregation
-- Limitation: Harder to reuse intermediate results
-- Verdict: Best choice for production
select a.address || ' ' || coalesce(a.address2, '') AS store_address, 
sum(p.amount) as revenue
from public.payment p 
inner join public.rental r on p.rental_id = r.rental_id 
inner join public.inventory i on i.inventory_id = r.inventory_id
inner join public.store s on i.store_id = s.store_id 
inner join public.address a on s.address_id = a.address_id
where p.payment_date >= '2017-04-01'
group by s.store_id, store_address;

-- CTE
-- Logical complexity: Medium (splits transformation and aggregation)
-- Resource usage: Slightly higher (temporary result creation)
-- Readability: High (clean separation)
-- Performance: Slightly worse than JOIN
-- Limitation: Extra layer not needed for simple aggregation
-- Verdict: Good for maintainability, not optimal for performance
with temp_table as (
select a.address || ' ' || coalesce(a.address2, '') AS store_address,
p.amount from public.payment p
inner join public.rental r on p.rental_id = r.rental_id
inner join public.inventory i on r.inventory_id = i.inventory_id
inner join public.store s on i.store_id = s.store_id
inner join public.address a on s.address_id = a.address_id
where p.payment_date >= '2017-04-01')
select store_address, sum(amount) as revenue
from temp_table group by store_address;

-- Subquery
-- Logical complexity: Medium
-- Resource usage: Similar to CTE but less optimized by planner
-- Readability: Medium–Low (nested structure)
-- Performance: Slightly worse than JOIN
-- Limitation: Harder to extend
-- Verdict: Acceptable but not ideal
select store_address, sum(amount) as revenue
from (  
select a.address || ' ' || coalesce(a.address2, '') as store_address, p.amount
from public.payment p
inner join public.rental r on p.rental_id = r.rental_id
inner join public.inventory i on r.inventory_id = i.inventory_id
inner join public.store s on i.store_id = s.store_id
inner join public.address a on s.address_id = a.address_id
where p.payment_date >= '2017-04-01') as store_data
group by store_address;
-- inner join ensures only valid payment rental inventory store chains are counted

-- I would use JOIN approach because it performs aggregation 
-- directly on transactional tables, ensuring optimal 
-- performance and avoiding extra memory usage from intermediate results.



-- Task 3
-- The marketing department in our stores aims to identify 
-- the most successful actors since 2015 to boost customer 
-- interest in their films. Show top-5 actors by number of 
-- movies (released since 2015) they took part in (columns: first_name, 
-- last_name, number_of_movies, sorted by number_of_movies in descending order)

-- Join
-- Logical complexity: Medium
-- Resource usage: Efficient (direct aggregation)
-- Readability: Good
-- Performance: Optimal
-- Limitation: Slightly dense join chain
-- Verdict: Best choice
select first_name, last_name, count(fa.film_id) as number_of_movies
from public.film f inner join public.film_actor fa on f.film_id=fa.film_id 
inner join public.actor a on a.actor_id=fa.actor_id 
where release_year>=2015
group by a.actor_id 
order by number_of_movies desc limit 5;

-- CTE
-- Logical complexity: Medium
-- Resource usage: Slightly higher due to intermediate dataset
-- Readability: Very high (clear actor-film mapping)
-- Performance: Slightly lower than JOIN
-- Limitation: Not necessary for simple aggregation
-- Verdict: Good alternative for readability
with actor_film_list as (
select a.actor_id, first_name, last_name, f.film_id
from film f 
inner join film_actor fa on f.film_id = fa.film_id 
inner join actor a on a.actor_id = fa.actor_id 
where f.release_year >= 2015)
select actor_id, first_name, last_name, 
count(film_id) as number_of_movies
from actor_film_list
group by actor_id, first_name, last_name
order by number_of_movies desc 
limit 5;

-- Subquery
-- Logical complexity: Medium–High
-- Resource usage: Higher (nested execution)
-- Readability: Lower
-- Performance: Less optimal
-- Limitation: Harder to debug and extend
-- Verdict: Least preferred
select sub.actor_id, first_name, last_name, count(sub.film_id) as number_of_movies
from (
select a.actor_id, first_name, last_name, f.film_id
from public.film f 
inner join public.film_actor fa on f.film_id = fa.film_id 
inner join public.actor a on a.actor_id = fa.actor_id 
where f.release_year >= 2015) as sub
group by sub.actor_id, first_name, last_name
order by number_of_movies desc 
limit 5;
-- inner join ensures only actors with films are included

-- I would use JOIN approach because it allows 
-- straightforward aggregation on related tables, 
-- making it both efficient and easy to execute without added complexity.



-- Task 4
-- The marketing team needs to track the production trends of 
-- Drama, Travel, and Documentary films to inform genre-specific 
-- marketing strategies. Show number of Drama, Travel, Documentary 
-- per year (include columns: release_year, number_of_drama_movies, 
-- number_of_travel_movies, number_of_documentary_movies), sorted by 
-- release year in descending order. Dealing with NULL values is encouraged)

-- Join
-- Logical complexity: Medium
-- Resource usage: Efficient
-- Readability: Medium (multiple CASE expressions inline)
-- Performance: Good
-- Limitation: Harder to scale if more categories added
-- Verdict: Good but less clean
select f.release_year,
count(case when c.name = 'Drama' then 1 end) as number_of_drama_movies,
count(case when c.name = 'Travel' then 1 end) as number_of_travel_movies,
count(case when c.name = 'Documentary' then 1 end) as number_of_documentary_movies
from public.film f
inner join public.film_category fc on f.film_id = fc.film_id
inner join public.category c on fc.category_id = c.category_id
group by f.release_year
order by f.release_year desc;

-- CTE
-- Logical complexity: Medium
-- Resource usage: Slightly higher
-- Readability: High (pre-filtered dataset simplifies aggregation)
-- Performance: Slightly lower but acceptable
-- Limitation: Extra step
-- Verdict: Best balance of readability and scalability
with filtered_films as (
select release_year, name as category_name
from public.film f
inner join public.film_category fc on f.film_id = fc.film_id
inner join public.category c on fc.category_id = c.category_id
where c.name in ('Drama', 'Travel', 'Documentary'))
select release_year,
sum(case when category_name = 'Drama' then 1 else 0 end) as number_of_drama_movies,
sum(case when category_name = 'Travel' then 1 else 0 end) as number_of_travel_movies,
sum(case when category_name = 'Documentary' then 1 else 0 end) as number_of_documentary_movies
from filtered_films
group by release_year
order by release_year desc;

-- Subquery
-- Logical complexity: Medium–High
-- Resource usage: Higher
-- Readability: Medium–Low
-- Performance: Slightly worse than JOIN
-- Limitation: Less flexible
-- Verdict: Not optimal
select release_year,
sum(case when sub.name = 'Drama' then 1 else 0 end) as number_of_drama_movies,
sum(case when sub.name = 'Travel' then 1 else 0 end) as number_of_travel_movies,
sum(case when sub.name = 'Documentary' then 1 else 0 end) as number_of_documentary_movies
from (
select release_year, name
from public.film f
inner join public.film_category fc on f.film_id = fc.film_id
inner join public.category c on fc.category_id = c.category_id) as sub
group by sub.release_year
order by sub.release_year desc;
-- inner join  excludes films without category mapping

-- I would use CTE approach because the task 
-- involves multiple conditional aggregations, 
-- and CTE improves readability and maintainability
-- by separating filtering logic from final aggregation.



-- Part 2

-- Task 1
-- The HR department aims to reward top-performing employees in 2017 
-- with bonuses to recognize their contribution to stores revenue. 
-- Show which three employees generated the most revenue in 2017? 

-- Join
-- Logical complexity: Low
-- Resource usage: Efficient aggregation
-- Readability: High
-- Performance: Optimal
-- Limitation: None significant
-- Verdict: Best solution
select first_name, last_name, 
max(store_id) as store_id, 
sum(amount) as total_revenue
from public.payment p
inner join public.staff s on p.staff_id = s.staff_id
where p.payment_date >= '2017-01-01' and p.payment_date <= '2017-12-31'
group by s.staff_id
order by total_revenue desc
limit 3;

-- CTE
-- Logical complexity: Medium
-- Resource usage: Slightly higher
-- Readability: High
-- Performance: Slightly lower than JOIN
-- Limitation: Extra step
-- Verdict: Acceptable but not optimal
with staff_performance as (
select first_name, last_name, 
max(store_id) as store_id, 
sum(amount) as total_revenue
from public.payment p
inner join public.staff s on p.staff_id = s.staff_id
where p.payment_date >= '2017-01-01' and p.payment_date <= '2017-12-31'
group by s.staff_id)
select first_name, last_name, store_id, total_revenue
from staff_performance
order by total_revenue desc
limit 3;

-- Subquery
-- Logical complexity: Medium
-- Resource usage: Slightly higher
-- Readability: Medium–Low
-- Performance: Slightly worse
-- Limitation: Harder to maintain
-- Verdict: Not preferred
select first_name, last_name, store_id, total_revenue
from (
select first_name, last_name, 
max(store_id) as store_id, 
sum(amount) as total_revenue
from public.payment p
inner join public.staff s on p.staff_id = s.staff_id
where p.payment_date >= '2017-01-01' and p.payment_date <= '2017-12-31'
group by s.staff_id) as sub
order by total_revenue desc
limit 3;
-- inner join excludes payments not linked to staff

-- I would use JOIN approach because the query is a 
-- simple aggregation, and JOIN provides the most 
-- direct and efficient way to calculate results.


-- Task 2
-- The management team wants to identify the most popular movies 
-- and their target audience age groups to optimize marketing efforts. 
-- Show which 5 movies were rented more than others (number of rentals), 
-- and what's the expected age of the audience for these movies?

-- Join
-- Logical complexity: Medium
-- Resource usage: Efficient aggregation
-- Readability: Good
-- Performance: Optimal
-- Limitation: CASE logic inline
-- Verdict: Best solution
select title, rating,
case 
when rating = 'G' then 'General Audiences'
when rating = 'PG' then 'Parental Guidance Suggested'
when rating = 'PG-13' then 'Parents Strongly Cautioned'
when rating = 'R' then 'Restricted'
when rating = 'NC-17' then 'Adults Only'
end as age_group,
count(rental_id) as number_of_rentals
from public.film f
inner join public.inventory i on f.film_id = i.film_id
inner join public.rental r on i.inventory_id = r.inventory_id
group by f.film_id, f.rating
order by number_of_rentals desc
limit 5;


-- CTE
-- Logical complexity: Medium
-- Resource usage: Slightly higher
-- Readability: High
-- Performance: Slightly lower
-- Limitation: Extra step
-- Verdict: Good for clarity
with film_rentals as (
select title, rating, rental_id
from public.film f
inner join public.inventory i on f.film_id = i.film_id
inner join public.rental r on i.inventory_id = r.inventory_id)
select title, rating,
case 
when rating = 'G' then 'General Audiences'
when rating = 'PG' then 'Parental Guidance Suggested'
when rating = 'PG-13' then 'Parents Strongly Cautioned'
when rating = 'R' then 'Restricted'
when rating = 'NC-17' then 'Adults Only'
end as age_group,
count(rental_id) as number_of_rentals
from film_rentals
group by title, rating
order by number_of_rentals desc
limit 5;

-- Subquery
-- Logical complexity: Medium–High
-- Resource usage: Higher
-- Readability: Lower
-- Performance: Less optimal
-- Limitation: Harder to scale
-- Verdict: Least preferred
select title, rating,
case 
when sub.rating = 'G' then 'General Audiences'
when sub.rating = 'PG' then 'Parental Guidance Suggested'
when sub.rating = 'PG-13' then 'Parents Strongly Cautioned'
when sub.rating = 'R' then 'Restricted'
when sub.rating = 'NC-17' then 'Adults Only'
end as age_group,
count(rental_id) as number_of_rentals
from (
select title, rating, rental_id
from public.film f
inner join public.inventory i on f.film_id = i.film_id
inner join public.rental r on i.inventory_id = r.inventory_id) as sub
group by title, rating
order by number_of_rentals desc
limit 5;
-- inner join only films that were rented are included

-- I would use JOIN approach because it efficiently handles
-- counting and grouping operations without introducing unnecessary intermediate steps.


-- Part 3

-- The stores’ marketing team wants to analyze actors' inactivity
-- periods to select those with notable career breaks for targeted 
-- promotional campaigns, highlighting their comebacks or consistent 
-- appearances to engage customers with nostalgic or reliable film stars
-- The task can be interpreted in various ways, and here are a few options (provide solutions for each one):
-- V1: gap between the latest release_year and current year per each actor;

-- Join
-- Logical complexity: Low
-- Resource usage: Efficient
-- Readability: High
-- Performance: Optimal
-- Limitation: None
-- Verdict: Best solution
select first_name, last_name, 
extract(year from current_date) - max(release_year) as inactive_years
from public.actor a
inner join public.film_actor fa on a.actor_id = fa.actor_id
inner join public.film f on fa.film_id = f.film_id
group by a.actor_id;

-- CTE
-- Logical complexity: Medium
-- Resource usage: Slightly higher
-- Readability: Very high
-- Performance: Slightly lower
-- Limitation: Extra step
-- Verdict: Good alternative
with actor_last_movie as (
select first_name, last_name, 
max(f.release_year) as last_year
from public.actor a
inner join public.film_actor fa on a.actor_id = fa.actor_id
inner join public.film f on fa.film_id = f.film_id
group by a.actor_id, a.first_name, a.last_name)
select first_name, last_name, 
extract(year from current_date) - last_year as inactive_years
from actor_last_movie;

-- Subquery
-- Logical complexity: Medium
-- Resource usage: Slightly higher
-- Readability: Medium–Low
-- Performance: Slightly worse
-- Limitation: Nested logic
-- Verdict: Acceptable but not optimal
select first_name, last_name, 
extract(year from current_date) - last_year as inactive_years
from (
select first_name, last_name, 
max(release_year) as last_year
from public.actor a
inner join public.film_actor fa on a.actor_id = fa.actor_id
inner join public.film f on fa.film_id = f.film_id
group by a.actor_id, a.first_name, a.last_name
) as sub;
-- INNER JOIN → only actors with at least one film are included

-- I would use JOIN approach because it is a simple aggregation
-- problem, and JOIN ensures optimal performance with minimal complexity.

-- V2: Gaps Between Sequential Films per Actor

-- Join
-- Logical complexity: High (self-join)
-- Resource usage: Heavy (multiple joins on same tables)
-- Readability: Low
-- Performance: Can degrade significantly
-- Limitation: Expensive for large datasets
-- Verdict: Works but not ideal
select first_name, last_name, release_year as year_1, 
min(f2.release_year) as year_2,
min(f2.release_year) - f1.release_year as career_break
from public.actor a
inner join public.film_actor fa1 on a.actor_id = fa1.actor_id
inner join public.film f1 on fa1.film_id = f1.film_id
inner join public.film_actor fa2 on a.actor_id = fa2.actor_id
inner join public.film f2 on fa2.film_id = f2.film_id
where f2.release_year > f1.release_year
group by a.actor_id, a.first_name, a.last_name, f1.release_year;

-- CTE
-- Logical complexity: Medium–High
-- Resource usage: Moderate
-- Readability: High (step-by-step logic)
-- Performance: Better than raw JOIN approach
-- Limitation: Still heavy due to comparisons
-- Verdict: Best option for this task
with actor_films as (
select actor_id, first_name, last_name, release_year
from public.actor a
inner join public.film_actor fa on a.actor_id = fa.actor_id
inner join public.film f on fa.film_id = f.film_id),
sequential_gaps as (
select first_name, last_name, release_year as start_year,
min(af2.release_year) as next_year
from actor_films af1
inner join actor_films af2 on af1.actor_id = af2.actor_id
where af2.release_year > af1.release_year
group by af1.actor_id, af1.first_name, af1.last_name, af1.release_year)
select first_name, last_name, 
next_year - start_year as career_break_duration
from sequential_gaps;

-- Subquery
-- Logical complexity: High
-- Resource usage: High (correlated subquery)
-- Readability: Low
-- Performance: Worst among three
-- Limitation: Poor scalability
-- Verdict: Avoid in production
select first_name, last_name, 
next_year - sub.start_year as career_break_duration
from (
select first_name, last_name, 
release_year as start_year,
(select min(f2.release_year) 
 from public.film f2 
 inner join public.film_actor fa2 on f2.film_id = fa2.film_id 
 where fa2.actor_id = a.actor_id 
 and f2.release_year > f1.release_year) as next_year
    from public.actor a
    inner join public.film_actor fa1 on a.actor_id = fa1.actor_id
    inner join public.film f1 on fa1.film_id = f1.film_id
) as sub
where sub.next_year is not null;
-- INNER JOIN → ensures only valid actor-film relationships

-- I would use CTE approach because the logic is 
-- complex and requires step-by-step processing, which CTE 
-- handles more clearly and maintainably than JOIN or subquery.