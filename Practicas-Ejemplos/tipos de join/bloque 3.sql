use sakila;

/*
Ejercicio 1
Obtén los clientes residentes en países donde exista al menos un cliente registrado cuyo
importe total pagado sea igual o superior a 200. Ese cliente de referencia puede ser
el propio cliente mostrado y puede estar activo o inactivo. Su total incluye todos sus
pagos, también los que no tienen alquiler asociado. La residencia se determina mediante customer.address_id, address.city_id y city.country_id.
Muestra customer_id, first_name, last_name y country, una sola vez por cliente, aunque en su país existan varios clientes que alcancen 200.
El cliente mostrado no necesita tener pagos ni alquileres.
Excluye a quienes no tengan un país identificable. Ordena por country y customer_id.
*/

with subconsulta as
(
select cus.customer_id, country
from payment p
join customer cus on p.customer_id = cus.customer_id
join address a on cus.address_id = a.address_id
join city cit on a.city_id = cit.city_id
join country cou on cit.country_id = cou.country_id
group by cus.customer_id, country
having sum(amount) >= 200
)

select cus.customer_id, first_name, last_name, cou.country
from customer cus
join address a on cus.address_id = a.address_id
join city cit on a.city_id = cit.city_id
join country cou on cit.country_id = cou.country_id
where cou.country in (select subconsulta.country from subconsulta);

/*
Ejercicio 2
Obtén las películas en cuyo reparto participe al menos un actor que figure en 35 o más
películas distintas del catálogo. La filmografía incluye títulos con o sin copias y alquileres.
Muestra film_id, title y rating, una vez por película aunque varios actores de su reparto
cumplan la condición. Excluye las películas sin reparto. Ordena por title y film_id.
*/

with subconsulta as
(
select actor_id, count(film_id) as conteo
from film_actor
group by actor_id
having count(film_id) >= 35
)

select distinct f.film_id, title, rating
from film f
join film_actor fa on f.film_id = fa.film_id 
where actor_id in (select actor_id from subconsulta)
order by title, film_id;

/*
Ejercicio 3
Construye la distribución de copias físicas según su número de alquileres. Muestra
numero_alquileres y numero_copias, con una fila por cada cantidad que tenga al menos
una copia. Incluye todas las filas de inventory, asignando cero a las copias nunca alquiladas.
Cada rental_id cuenta una vez, esté devuelto o pendiente. Si el inventario está
vacío, el resultado estará vacío. Ordena por numero_alquileres ascendente.
*/
with subconsulta as
(
select count(rental_id)  as numero_alquileres, i.inventory_id
from inventory i
left join rental r on i.inventory_id = r.inventory_id
group by i.inventory_id
)

select numero_alquileres, count(inventory_id) as numero_alquileres
from subconsulta
group by numero_alquileres
order by numero_alquileres asc;

/*
Ejercicio 4
Para cada país registrado, muestra country_id, country, pagado_por_residentes y
coste_inventario. pagado_por_residentes es la suma de todos los pagos de los clientes que residan en el país, incluidos los que no tienen alquiler asociado; la residencia
del cliente se determina por customer.address_id y la cadena address, city y country, no
por su tienda de asignación. coste_inventario es la suma del replacement_cost de las
películas por cada ejemplar físico de las tiendas situadas en ese país: localiza la tienda
mediante store.address_id y cuenta cada inventory_id una vez, aunque no se haya
alquilado. Una misma película puede aportar varias copias, del mismo o de diferentes
países. Incluye países sin clientes, sin pagos, sin tiendas o sin inventario con cero en la
magnitud correspondiente. Muestra una fila por país, ordenada por country_id.
*/

