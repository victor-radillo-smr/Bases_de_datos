use sakila;

/*
Ejercicio 1
Obtén los actores que hayan participado en al menos una película alquilada 30 veces o
más en total. Cuenta cada rental_id una vez, en cualquier tienda y tanto si está devuelto
como si no. Muestra actor_id, first_name y last_name, una sola vez por actor aunque
varias de sus películas cumplan la condición. Las películas sin alquileres no cumplen.
Ordena por last_name, first_name y actor_id.
*/


with subconsulta as
(
select f.film_id, count(distinct rental_id) as conteo
from film f
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
group by f.film_id
)

select distinct a.actor_id, first_name, last_name
from actor a
join film_actor fc on a.actor_id = fc.actor_id
join subconsulta s on fc.film_id = s.film_id
where conteo >=30
order by last_name, first_name, actor_id;

/*
Ejercicio 2
Obtén las copias físicas de películas en cuyo reparto participe al menos un actor cuya
filmografía tenga una duración media estrictamente superior a 130 minutos. Para calcular la media de un actor, cuenta cada uno de sus títulos una vez, aunque no tenga
copias ni alquileres, e ignora duraciones nulas; un actor sin duración conocida no cumple.
Muestra inventory_id, film_id y store_id, una fila por copia, aunque varios actores del
título cumplan la condición. Incluye las copias nunca alquiladas. Ordena por film_id,
store_id e inventory_id.
*/
with subconsulta as
(
select actor_id, avg(length) as media
from film_actor fc
join film f on fc.film_id = f.film_id
group by actor_id
having media > 130
)

select distinct  inventory_id, f.film_id, store_id
from inventory i
join film f on i.film_id = f.film_id
join film_actor fc on f.film_id = fc.film_id
join subconsulta s on fc.actor_id = s.actor_id
where s.actor_id = fc.actor_id
order by  film_id, store_id, inventory_id;

/*
Ejercicio 3
Para cada clasificación por edades (rating) presente en el catálogo, muestra rating,
minimo_actores, maximo_actores y numero_peliculas. Los dos primeros valores son el
menor y el mayor número de actores distintos en el reparto de una película de esa
clasificación; el último es su número de títulos. Cada película cuenta una vez, tenga o
no inventario o alquileres; las películas sin reparto tienen cero actores. Si hay películas
con rating nulo, reúne esas películas en una fila propia. No muestres clasificaciones sin
películas. Ordena primero la fila de valor nulo si existe y después las clasificaciones en el
orden de Sakila: G, PG, PG-13, R y NC-17.
*/
with subconsulta as
(
select f.film_id, count(actor_id) as conteo
from film f 
left join film_actor fc on f.film_id = fc.film_id
group by f.film_id
)

select rating, min(conteo) as minimo_actores, max(conteo) as maximo_actores,  count(f.film_id) as numero_peliculas
from film f
join subconsulta s on f.film_id = s.film_id 
group by rating
order by rating;

/*
Ejercicio 4
Para cada categoría registrada, muestra category_id, name, recaudacion y coste_copias.
recaudacion es la suma de los pagos asociados a los alquileres de sus películas, por
todas las copias y tiendas; los pagos sin rental_id no se atribuyen a ninguna categoría.
coste_copias es la suma del replacement_cost de cada ejemplar físico de esas películas,
contando una vez cada inventory_id, aunque nunca se haya alquilado. Una película
perteneciente a varias categorías aporta sus pagos y copias una vez a cada categoría.
Incluye las categorías sin películas, sin copias o sin pagos, con cero en la magnitud
correspondiente. Muestra una fila por categoría, ordenada por category_id.
*/

with subconsulta as
(
select inventory_id, sum(amount) as recaudacion
from payment p
join rental r on p.rental_id = r.rental_id
group by inventory_id
)


select c.category_id, name, sum(recaudacion) as recaudacion,  sum(replacement_cost) as coste_copias
from category c
join film_category fc on c.category_id = fc.category_id
join film f on fc.film_id = f.film_id
join inventory i on f.film_id = i.film_id
join subconsulta s on i.inventory_id = s.inventory_id
group by category_id
order by category_id;

/*
Ejercicio 5
Obtén las películas cuyos ingresos positivos asociados a alquileres sean
estrictamente superiores al 0,2 % de esos ingresos en todo el sistema. Los ingresos de un título
suman únicamente los pagos de amount estrictamente positivo asociados mediante
payment.rental_id a alquileres de cualquiera de sus copias y tiendas.
La referencia global usa los mismos pagos: excluye importes cero o negativos y pagos sin rental_id.
Un alquiler puede tener varios pagos positivos y todos deben contarse una vez.
Muestra film_id, title e ingresos, una fila por título.
Los títulos sin tales ingresos no cumplen; sino existen pagos positivos asociados a 
alquileres, el resultado estará vacío.
No redondees antes de comparar. Ordena por ingresos descendente y film_id ascendente.
*/

select f.film_id, title, sum(amount) as ingresos
from film f
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
join payment p on r.rental_id = p.rental_id
group by f.film_id
having ingresos > (select sum(amount)*0.002 from payment)
order by ingresos desc, film_id asc;

/*
Ejercicio 6
Obtén las categorías cuyo número de películas distintas sea estrictamente superior al
número medio de películas por categoría registrada. La media incluye las categorías sin
películas con valor cero. Un título que pertenezca a varias categorías cuenta una vez en
cada una; los títulos sin categoría no participan en esta media. Muestra category_id, name
y numero_peliculas, una fila por categoría. Si no existen categorías, el resultado estará
vacío. No redondees antes de comparar. Ordena por numero_peliculas descendente y
category_id ascendente.
*/
with subconsulta as
(
select category_id, count(film_id) as numero_peliculas
from film_category
group by category_id
)

select c.category_id, name, ifnull(numero_peliculas,0) as numero_peliculas
from category c
left join subconsulta s on c.category_id = s.category_id
where numero_peliculas > (select avg(ifnull(s.numero_peliculas, 0)) from category c left join subconsulta s on c.category_id = s.category_id)
group by c.category_id
order by numero_peliculas desc, category_id asc;


/*
Ejercicio 7
Obtén los alquileres cuya recaudación total sea estrictamente superior a la recaudación
media de los alquileres anteriores del mismo cliente. La recaudación de un alquiler suma
todos los pagos asociados mediante payment.rental_id, y vale cero si no tiene pagos; los
pagos sin alquiler asociado no participan. El cliente del alquiler se determina por rental.customer_id.
Un alquiler es anterior si su rental_date es menor o, cuando la fecha y hora coinciden, si su rental_id es menor.
El alquiler examinado no participa en su referencia.
Si no existen alquileres anteriores del cliente, exclúyelo del resultado. 
Incluye alquileres devueltos o pendientes. Muestra rental_id, customer_id, rental_date y total_pagado, una
fila por alquiler. No redondees antes de comparar. Ordena por customer_id, rental_date y rental_id.
*/

with subconsulta as
(
select p.rental_id, r.customer_id, rental_date, sum(amount) as total_pagado
from rental r
join payment p on r.rental_id = p.rental_id
group by p.rental_id
)

select*
from subconsulta
where rental_id <= rental_id;

-- no se como hacerlo me parece muy complicado sacar la fecha de antes para compararla con la actual.

/*
Ejercicio 8
Obtén las películas cuya duración sea estrictamente superior a la duración media de los
títulos que compartan al menos un actor con ellas. Cada título de referencia participa
una sola vez, aunque comparta varios actores. La película examinada también participa
en la referencia si tiene reparto. Incluye títulos sin inventario ni alquileres. Ignora las
duraciones nulas al calcular la media y excluye del resultado películas con duración
nula o sin reparto; si no queda ninguna duración conocida de referencia, no se cumple
la comparación. Muestra film_id, title y length, una vez por película, ordenados por
length descendente y film_id ascendente.
*/

with subconsulta as
(
select actor_id, f.film_id, length
from film_actor fc
join film f on fc.film_id = f.film_id
)

select distinct f.film_id, title, f.length
from film f
join subconsulta s on f.film_id = s.film_id
order by length desc, film_id asc;

-- tampoco se hacerlo esta es la solucion que me dio la ia y la entiendo menos todavia

SELECT
    f.film_id,
    f.title,
    f.length
FROM film f
WHERE f.length IS NOT NULL
  AND f.length > (
      SELECT AVG(referencias.length)
      FROM (
          SELECT DISTINCT f2.film_id, f2.length
          FROM film_actor fa1
          JOIN film_actor fa2
              ON fa1.actor_id = fa2.actor_id
          JOIN film f2
              ON fa2.film_id = f2.film_id
          WHERE fa1.film_id = f.film_id
            AND f2.length IS NOT NULL
      ) AS referencias
  )
ORDER BY f.length DESC, f.film_id ASC;

