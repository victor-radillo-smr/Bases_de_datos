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

-- BLOQUE1

/*
Ejercicio 1
Obtén las películas que pertenezcan al menos a una categoría con 65 o más películas
distintas en el catálogo, tengan o no copias y alquileres. Muestra film_id, title y length.
Cada película debe aparecer una sola vez, aunque pertenezca a varias categorías que
cumplan la condición. No cuentes películas sin categoría para decidir qué categorías
cumplen. Ordena por title y, en caso de empate, por film_id
*/

Select category_id, count(distinct film_id)
from film_category 
group by category_id
having count(distinct film_id);

select film_id, title, length
from film;

-- Resultado
select film_id, title, length
from film
join film_category using(film_id)
where category_id in (Select category_id
from film_category 
group by category_id
having count(distinct film_id)>=65)
order by title, film_id;


/*
Ejercicio 2
Obtén el detalle de todos los pagos de los clientes cuyo importe total pagado sea estrictamente
superior a 180. La suma incluye todos sus pagos, incluso los que no estén vinculados a un alquiler.
Muestra payment_id, customer_id, payment_date y amount, con una fila
por pago. Los clientes sin pagos no aportan filas. Ordena por customer_id, payment_date
y payment_id.
*/
-- subconsulta
Select customer_id
from payment
group by customer_id
having sum(amount) > 100;

-- resultado
SELECT 
    payment_id, customer_id, payment_date, amount
FROM
    payment
WHERE
    customer_id IN (SELECT 
            customer_id
        FROM
            payment
        GROUP BY customer_id
        HAVING SUM(amount) > 100)
ORDER BY customer_id , payment_date;

/*
Ejercicio 3
Construye la distribución de clientes según su número de alquileres: muestra
numero_alquileres y numero_clientes. Debe haber una fila por cada cantidad de alquileres que tenga al menos un cliente.
Incluye a todos los clientes registrados, asignando
cero a quienes no tengan alquileres. Cada alquiler se cuenta una vez, esté devuelto o
pendiente. Ordena por numero_alquileres ascendente.
*/

-- resultado.

SELECT 
    num_alquileres,
    COUNT(customer_id) AS clientes_que_hicieron_esos_alquileres
FROM
    (SELECT 
        customer_id, COUNT(rental_id) AS num_alquileres
    FROM
        rental
    GROUP BY customer_id) AS num_alquleres_por_clientes
GROUP BY num_alquileres
ORDER BY num_alquileres;

/*
Ejercicio 4
Para cada tienda registrada, muestra store_id, total_pagado_clientes y numero_copias.
total_pagado_clientes es la suma de todos los pagos de los clientes asignados a esa
tienda mediante customer.store_id, aunque el alquiler corresponda a otra tienda o
payment.rental_id sea nulo. numero_copias es el número de ejemplares físicos en el
inventario de esa tienda, contando cada inventory_id una sola vez, haya sido alquilado
o no. Incluye las tiendas sin clientes, sin pagos o sin inventario, con cero en la magnitud
correspondiente. Debe haber una fila por tienda, ordenada por store_id.
*/



-- BLOQUE 2

/*
Ejercicio 1
Obtén los actores que hayan participado en al menos una película alquilada 30 veces o
más en total. Cuenta cada rental_id una vez, en cualquier tienda y tanto si está devuelto
como si no. Muestra actor_id, first_name y last_name, una sola vez por actor aunque
varias de sus películas cumplan la condición. Las películas sin alquileres no cumplen.
Ordena por last_name, first_name y actor_id.
*/

select actor_id, first_name, last_name
from actor
where 30<= (select count(rental_id)from rental)
order by last_name, first_name, actor_id;

with numero_peliculas_alquiladas as (select inventory_id, count(rental_id) as conteo from rental)
select actor_id, first_name, last_name
from actor
join film_actor using(actor_id)
join film using(film_id)
join inventory using(film_id)
join numero_peliculas_alquiladas using(inventory_id)
where conteo >= 30;

-- gemini
-- 1. 
select film_id, count(rental_id) as conteo
from rental
join inventory using (inventory_id)
group by film_id
having conteo >= 30;

-- 2.
select actor_id, first_name, last_name
from actor
join film_actor using(actor_id)
join film using (film_id)
order by last_name, first_name, actor_id;
