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

-- pruebas en casa sin mirar nada

with subconsulta as(
select store_id, sum(amount) as total_pagado_clientes
from payment p
right join customer c on p.customer_id = c.customer_id
group by store_id 
)

select s.store_id, total_pagado_clientes, count(inventory_id) as num_copias
from rental r join subconsulta s on r.rental_id = s.rental_id
group by s.store_id;

select c.store_id, sum(amount) as total_pagado_clientes, count(distinct i.inventory_id) as num_copias
from inventory i
left join rental r on i.inventory_id = r.inventory_id
left join payment p on r.rental_id = p.rental_id
left join customer c on p.customer_id = c.customer_id
group by c.store_id;

select store_id, (select sum(amount) from payment) as total_pagado_clientes, (select count(distinct inventory_id) from inventory) as num_copias
from customer
group by store_id;

select store_id, (select sum(amount) from payment p join customer c on p.customer_id = c.customer_id where c.store_id = s.store_id), (select count(distinct inventory_id) from inventory) as num_copias
from customer
group by store_id;

-- ha estado 1h y 36 minutos no puedo hacerlas 


-- camino store->inventory->rental->payment
-- select ifnull(store_id (inventory)0), sum(amount) as total_pagado, count(i.inventory_id) as num_copias
with tabla_pagado_clientes as(
select sum(amount) as total_pagado
from customer c
join payment p on c.customer_id = p.customer_id
group by c.store_id
)


select i.store_id, sum(amount) as total_pagado, count(distinct i.inventory_id) as num_copias
from store s
right join inventory i on s.store_id = i.inventory_id
right join rental r on i.inventory_id = r.inventory_id
right join payment p on r.rental_id = p.rental_id
group by i.store_id
order by s.store_id;

/*
Ejercicio 5
Obtén las películas cuya duración sea estrictamente superior a la duración media del
catálogo completo. Muestra film_id, title y length, una vez por película, incluyendo
las que no tengan inventario ni alquileres. Para calcular la media ignora las duraciones
nulas y exclúyelas también del resultado; si no hay ninguna duración conocida, no debe
aparecer ninguna película. Ordena por length descendente y film_id ascendente.
*/

Select f.film_id, title as pelicula, length as duracion
from film
left join inventory i on f.film_id = i.film_id
left join rental r on i.inventory_id = r.inventory_id
where length > (select avg(length) from film)
order by length desc, f.film_id asc;

-- solucion buena
Select film_id, title as pelicula, length as duracion
from film 
where length > (select avg(length) from film)
group by film_id
order by length desc, film_id asc;

/*
Ejercicio 6
Obtén los clientes cuyo importe total pagado sea estrictamente superior al importe
medio pagado por cliente registrado. Para esa referencia, reparte la suma de todos los
pagos entre todos los clientes registrados, incluidos los que no tienen pagos. Incluye en
las sumas los pagos sin alquiler asociado. Muestra customer_id, first_name, last_name y
total_pagado; asigna total cero a los clientes sin pagos. Si no hay clientes, el resultado
estará vacío. No redondees antes de comparar. Ordena por total_pagado descendente y
customer_id ascendente.
*/

-- hay que dividir dos consultas para sacar la media de importe medio por cliente registrado
select
	(select sum(amount) from payment)
    /
    (select count(customer_id)from customer);
    
select c.customer_id, first_name, last_name, sum(amount) as total_pagado
from customer c
join payment p on c.customer_id = p.customer_id
group by c.customer_id
having total_pagado > ((select sum(amount) from payment) / (select count(customer_id)from customer))
order by total_pagado desc, c.customer_id asc;

/*
Ejercicio 7
Obtén las películas cuyo replacement_cost sea estrictamente superior al coste medio de
reposición de las películas con su misma clasificación por edades (rating). La película
examinada participa también en su grupo de referencia. Incluye películas sin copias ni alquileres. Excluye del resultado las películas con rating o replacement_cost nulo; ignora los
costes nulos al calcular cada media. Muestra film_id, title, rating y replacement_cost,
una vez por película. Ordena por rating, replacement_cost descendente y film_id.
*/
select rating,
	(select sum(replacement_cost) 
	from film)
	/
    (select count(replacement_cost)
	from film) as media_por_rating
    from film 
    group by rating;

-- with media_por_rating as(
select rating,
	(select sum(replacement_cost) 
	from film)
	/
    (select count(replacement_cost)
	from film) as media_por_rating
    from film 
    group by rating;
-- )

select rating, replacement_cost
from film
group by rating;

select film_id, title, rating, replacement_cost
from film
join media_por_rating using(rating)
where replacement_cost > media_por_rating.media_por_rating
group by film_id
order by rating asc;

SELECT @@SESSION.sql_mode, @@GLOBAL.sql_mode;
SET PERSIST sql_mode = sys.list_add(@@GLOBAL.sql_mode,  'ONLY_FULL_GROUP_BY');







-- BLOQUE 2

/*Ejercicio 1
Obtén los actores que hayan participado en al menos una película alquilada 30 veces o
más en total. Cuenta cada rental_id una vez, en cualquier tienda y tanto si está devuelto
como si no. Muestra actor_id, first_name y last_name, una sola vez por actor aunque
varias de sus películas cumplan la condición. Las películas sin alquileres no cumplen.
Ordena por last_name, first_name y actor_id.*/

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

-- solucion
-- era mi solucion cambiando el with un poco haciendo el join con film_id en vez de con inventory_id y agrupando por actor.

with numero_peliculas_alquiladas as 
(
	select film_id, count(rental_id) as conteo
	from inventory 
		join rental using (inventory_id) 
	group by film_id
)
select actor_id, first_name, last_name
from actor
	join film_actor using(actor_id)
	join film using(film_id)
	join inventory using(film_id)
	join numero_peliculas_alquiladas using(film_id)
where conteo >= 30
group by actor_id
order by last_name, first_name, actor_id;

select film_id, count(rental_id) as conteo from inventory join rental using (inventory_id) group by film_id; 


/*Ejercicio 2
[x]Obtén las copias físicas de películas en cuyo reparto participe al menos un actor cuya
filmografía tenga una duración media estrictamente superior a 130 minutos.

Para calcular la media de un actor, cuenta cada uno de sus títulos una vez, aunque no tenga
copias ni alquileres, e ignora duraciones nulas; un actor sin duración conocida no cumple.
Muestra inventory_id, film_id y store_id, una fila por copia, aunque varios actores del
título cumplan la condición. Incluye las copias nunca alquiladas. Ordena por film_id,
store_id e inventory_id.*/

with filmografia_superior_130 as 
(
	select actor_id, avg(length)
    from film_actor
		join film using (film_id)
	group by actor_id
    having avg(length) > 130
)

select  inventory_id, f.film_id, store_id
from filmografia_superior_130 fs
	join film_actor fa on fs.actor_id = fa.actor_id
	join film f on fa.film_id = f.film_id
	join inventory i on f.film_id = i.film_id
where fs.actor_id = fa.actor_id
order by film_id, store_id, inventory_id;

/*Ejercicio 3
Para cada clasificación por edades (rating) presente en el catálogo, muestra rating,
minimo_actores, maximo_actores y numero_peliculas. Los dos primeros valores son el
menor y el mayor número de actores distintos en el reparto de una película de esa
clasificación; el último es su número de títulos. Cada película cuenta una vez, tenga o
no inventario o alquileres; las películas sin reparto tienen cero actores. Si hay películas
con rating nulo, reúne esas películas en una fila propia. No muestres clasificaciones sin
películas. Ordena primero la fila de valor nulo si existe y después las clasificaciones en el
orden de Sakila: G, PG, PG-13, R y NC-17.*/


