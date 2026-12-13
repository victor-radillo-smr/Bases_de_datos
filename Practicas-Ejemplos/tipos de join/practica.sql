use sakila;

/*Ejercicio 1
Obtén los clientes residentes en países donde exista al menos un cliente registrado cuyo
importe total pagado sea igual o superior a 200. Ese cliente de referencia puede ser
el propio cliente mostrado y puede estar activo o inactivo. Su total incluye todos sus
pagos, también los que no tienen alquiler asociado. La residencia se determina mediante customer.address_id, address.city_id y city.country_id. Muestra customer_id,
first_name, last_name y country, una sola vez por cliente, aunque en su país existan varios
clientes que alcancen 200. El cliente mostrado no necesita tener pagos ni alquileres.
Excluye a quienes no tengan un país identificable. Ordena por country y customer_id.
*/



select  country_id
					from country 
					join city using (country_id)
					join address using (city_id)
					join customer using (address_id)
					join payment using (customer_id)
					group by customer_id
					having sum(amount) > 200;


select customer_id, country_id, country, sum(amount) as suma
from country 
join city using (country_id)
join address using (city_id)
join customer using (address_id)
join payment using (customer_id)
group by customer_id;

-- Solucion

select distinct c.customer_id, first_name, last_name, co.country
from customer c
join address a on c.address_id = a.address_id
join city ci on a.city_id = ci.city_id
join country co on ci.country_id = co.country_id
where co.country_id in (select  country_id
					from country 
					join city using (country_id)
					join address using (city_id)
					join customer using (address_id)
					join payment using (customer_id)
					group by customer_id
					having sum(amount) > 200)
group by c.customer_id
order by country, c.customer_id;

/*Ejercicio 3
[]Construye la distribución de copias físicas según su número de alquileres.
[]Muestra numero_alquileres y numero_copias, con una fila por cada cantidad que tenga al menos
una copia.
[]Incluye todas las filas de inventory, asignando cero a las copias nunca alquiladas. Cada rental_id cuenta 
  una vez, esté devuelto o pendiente.
 Si el inventario está
vacío, el resultado estará vacío. 
[x]Ordena por numero_alquileres ascendente.
*/
with subconsulta as
(
select count(rental_id) as a, i.inventory_id  as b
from inventory i 
left join rental r on i.inventory_id = r.inventory_id
group by i.inventory_id
)

select  a as num_alquileres, count(b) as num_copias
from subconsulta 
group by a
order by a asc;

-- Conseguí que me saliera solo. He tardado bastante, pero lo conseguí.

/*Ejercicio 5
[]Obtén los clientes que hayan realizado al menos un pago cuyo amount sea igual al mayor importe de pago individual
registrado en todo el sistema. 
[]Para cada uno muestra customer_id, first_name, last_name y total_pagado, que debe sumar todos sus pagos,
no solo los de importe máximo, incluidos los que no tienen alquiler asociado.
[]Incluye todos los clientes empatados en haber abonado ese importe máximo, una vez por cliente.
[]Si no hay pagos, el resultado estará vacío.
[]Ordena por total_pagado descendente y customer_id ascendente.*/


Select max(amount)
from payment;

select cus.customer_id, first_name, last_name, sum(amount) as total_pagado
from customer cus
join payment pay on cus.customer_id = pay.customer_id
where amount >= (Select max(amount) from payment)
group by cus.customer_id
order by total_pagado desc, cus.customer_id asc; 

-- Sé que el resultado está mal porque el WHERE filtra antes de hacer el GROUP BY, pero he intentado
-- hacerlo con HAVING y no sé cómo hacerlo, aunque sí me devuelve los clientes que tiene que devolver.

/*Ejercicio 7
[]Obtén los alquileres cuya película tenga una duración estrictamente superior a la duración media de los títulos
distintos que ha alquilado el cliente de ese alquiler.
[]La referencia
[]incluye todo el historial del cliente, tanto anterior como posterior al alquiler examinado; el
propio título participa una vez.
[]Cada película de referencia cuenta una sola vez aunque se haya alquilado repetidamente o en varias tiendas.
[]Ignora las duraciones nulas al calcular la media y excluye alquileres de películas con duración
nula; si no hay ninguna duración conocida de referencia, no se cumple la comparación.
[]Considera alquileres devueltos o pendientes.
[]Muestra rental_id, customer_id, film_id, title y length, una fila por alquiler.
[]Ordena por customer_id y rental_id.*/


with subconsulta as
(
select customer_id, avg(distinct length) as media
from film f
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
group by customer_id
)

select rental_id, r.customer_id, f.film_id, title, length
from film f
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
join subconsulta s on r.customer_id = s.customer_id
where length > media
order by customer_id, rental_id;
