use sakila;

-- Tipo 2: Muestra el film_id, el title y el rental_rate de las películas cuyo precio de alquiler sea mayor que el rental_rate medio de toda la tabla film.

with precio_alquiler as (Select film_id, title, rental_rate, avg(rental_rate) from film)
Select film_id, title, rental_rate
from precio_alquiler
join inventory using (film_id)
join rental using(inventory_id)
group by film_id
having avg(rental_rate) >rental_rate;



-- Tipo 2: Obtén el title y el length de las películas cuya duración sea menor que la duración media de toda la tabla film.

Select avg(length) from film;

select title, length
from film
where length < (Select avg(length) from film);

-- Tipo 2: Muestra el payment_id, el customer_id y el amount de los pagos cuyo importe sea superior al pago medio registrado en payment.



-- Tipo 3: Muestra el first_name y el last_name de los actores cuyo actor_id aparezca en film_actor para películas con rating = 'NC-17'.



-- Tipo 3 : Obtén el title de las películas cuyo film_id esté en la lista de film_id de películas que duran más de 180 minutos.



-- Tipo 3 : Muestra el film_id y el title de las películas que no aparecen en la tabla inventory.



-- Tipo 1 : Calcula el total de pagos (SUM(amount)) por cada customer_id en una subconsulta dentro del FROM (con su alias) y muestra solo los clientes cuya suma supere los 150.



-- Tipo 1: Calcula la duración media (AVG(length)) por cada rating dentro de una subconsulta en el FROM (con su alias) y muestra solo las clasificaciones con una media mayor que 120.


