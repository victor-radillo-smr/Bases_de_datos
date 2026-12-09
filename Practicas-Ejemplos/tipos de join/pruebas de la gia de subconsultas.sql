use sakila;

WITH film_count AS (
SELECT fa.actor_id, COUNT(fa.film_id) AS total_films
FROM film_actor AS fa
GROUP BY fa.actor_id
)
SELECT a.actor_id, a.first_name, a.last_name, fc.total_films
FROM film_count AS fc
JOIN actor AS a ON a.actor_id = fc.actor_id
WHERE fc.total_films >= 30
ORDER BY fc.total_films DESC, a.last_name, a.first_name;

-- variante

WITH film_count AS (
SELECT fa.actor_id, COUNT(*) AS total_films
FROM film_actor AS fa
GROUP BY fa.actor_id
)
SELECT a.actor_id, a.first_name, a.last_name, fc.total_films
FROM film_count AS fc
JOIN actor AS a ON a.actor_id = fc.actor_id
WHERE fc.total_films >= 40
ORDER BY fc.total_films DESC, a.last_name, a.first_name;

-- Reto
with subconsulta as
(
select r.customer_id, count(r.rental_id) as alquileres
from rental r
group by r.customer_id
)

select first_name, last_name, alquileres
from customer
join subconsulta using (customer_id)
where alquileres >=30
order by alquileres desc, first_name desc;
-- la hice mirando un poco la de arriba

-- variante 2

Select title, length
from film 
where length = (select min(length)from film);

-- reto autonomo 2

Select title, replacement_cost, rating
from film
where replacement_cost > (select avg(replacement_cost) from film where rating like 'PG');

--  where rating like 'PG'