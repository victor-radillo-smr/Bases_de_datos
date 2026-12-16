use sakila;

/*
Ejercicio 1
Obtén las películas que pertenezcan al menos a una categoría con 65 o más películas
distintas en el catálogo, tengan o no copias y alquileres. Muestra film_id, title y length.
Cada película debe aparecer una sola vez, aunque pertenezca a varias categorías que
cumplan la condición. No cuentes películas sin categoría para decidir qué categorías
cumplen. Ordena por title y, en caso de empate, por film_id.
*/
with subconsulta as
(
select category_id, count(distinct film_id)
from film_category
group by category_id
having count(distinct film_id) >=65
)

select f.film_id, title, length
from film f
join film_category fc on f.film_id = fc.film_id
join subconsulta s on fc.category_id = s.category_id
order by title, film_id;

/*
Ejercicio 2
Obtén el detalle de todos los pagos de los clientes cuyo importe total pagado sea estrictamente superior a 180.
La suma incluye todos sus pagos, incluso los que no estén vinculados a un alquiler.
Muestra payment_id, customer_id, payment_date y amount, con una fila
por pago. Los clientes sin pagos no aportan filas. Ordena por customer_id, payment_date y payment_id.
*/
with subconsulta as 
(
select customer_id, sum(amount) as total_pagado
from payment
group by customer_id
having sum(amount) > 180
)

select p.payment_id, p.customer_id, payment_date, amount
from payment p
join subconsulta s on p.customer_id = s.customer_id
group by p.payment_id;

/*
Ejercicio 3
Construye la distribución de clientes según su número de alquileres: muestra
numero_alquileres y numero_clientes.Debe haber una fila por cada cantidad de alquileres que tenga al menos
un cliente. Incluye a todos los clientes registrados, asignando
cero a quienes no tengan alquileres. Cada alquiler se cuenta una vez, esté devuelto o
pendiente. Ordena por numero_alquileres ascendente.
*/
with subconsulta as
(
select c.customer_id, count(rental_id) as num_alquileres
from customer c
left join rental r on c.customer_id = r.customer_id
group by customer_id
)

select num_alquileres, count(c.customer_id) as num_clientes
from subconsulta s
left join customer c on s.customer_id = c.customer_id 
group by num_alquileres
order by num_alquileres asc;

-- no entiendo poque va si count(c.customer_id) as num_clientes no esta agregada en un having ni en el group by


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
with subconsulta as 
(
select store_id, sum(amount) as total_pagado_clientes
from payment p
left join customer c on p.customer_id = c.customer_id
group by store_id
)

Select store_id, total_pagado_clientes, count(distinct inventory_id) as numero_copias
from inventory i
join subconsulta using (store_id)
group by store_id;

/*
Ejercicio 5
Obtén las películas cuya duración sea estrictamente superior a la duración media del
catálogo completo. Muestra film_id, title y length, una vez por película, incluyendo
las que no tengan inventario ni alquileres. Para calcular la media ignora las duraciones
nulas y exclúyelas también del resultado; si no hay ninguna duración conocida, no debe
aparecer ninguna película. Ordena por length descendente y film_id ascendente.
*/

select avg(length)
from film;

select film_id, title, length
from film
where length > (select avg(length) from film)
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
with subconsulta as
(
select customer_id, sum(ifnull(amount,0)) as total_pagado from payment group by customer_id
)
select c.customer_id, first_name, last_name, total_pagado
from  subconsulta s
left join customer c on s.customer_id = c.customer_id
having total_pagado > (select avg(total_pagado) from  subconsulta)
order by total_pagado desc, customer_id asc;

/*
Ejercicio 7
Obtén las películas cuyo replacement_cost sea estrictamente superior al coste medio de
reposición de las películas con su misma clasificación por edades (rating). La película
examinada participa también en su grupo de referencia. Incluye películas sin copias ni alquileres. Excluye del resultado las películas con rating o replacement_cost nulo; ignora los
costes nulos al calcular cada media. Muestra film_id, title, rating y replacement_cost,
una vez por película. Ordena por rating, replacement_cost descendente y film_id.
*/

select film_id, title, rating, replacement_cost
from film;

with coste_de_reparaciom_medio_por_rating as 
(
select rating, avg(replacement_cost) as media
from film
group by rating
)

select film_id, title, f.rating, replacement_cost
from film f
join coste_de_reparaciom_medio_por_rating cr on f.rating = cr.rating
where replacement_cost > media
order by rating, replacement_cost desc, film_id;

/*
Ejercicio 8
Obtén los clientes cuyo importe total pagado sea estrictamente superior al total pagado por cada uno de los demás
clientes asignados a su misma tienda mediante customer.store_id.
Cuenta todos los pagos del cliente, incluidos los que carezcan de alquiler asociado, y asigna total 
cero a los clientes sin pagos.
Si dos o más clientes empatan en el mayor total de una tienda, no muestres ninguno de ellos.
Una tienda con un único cliente lo selecciona, aunque no tenga pagos; una tienda sin clientes no aporta
filas. Muestra store_id, customer_id, first_name, last_name y total_pagado, una vez por
cliente, ordenados por store_id y customer_id.
*/

with suma_pagos as
(
select store_id, customer_id, sum(amount) as total_pagado
from payment
join customer using (customer_id)
group by customer_id
)
select c.store_id, c.customer_id, first_name, last_name, ifnull(total_pagado,0) as total_pagado
from customer c 
left join suma_pagos sp on c.customer_id = sp.customer_id
WHERE IFNULL(sp.total_pagado, 0) = (SELECT MAX(total_pagado) from suma_pagos where store_id = 1) or IFNULL(sp.total_pagado, 0) = (SELECT MAX(total_pagado) from suma_pagos  where store_id = 2);

-- sin acabar

/*
Ejercicio 9
Obtén los clientes que hayan alquilado todas las películas de la categoría Documentary
que, además, tengan rating igual a NC-17, rental_duration igual a 6 y una duración
estrictamente superior a la duración media de todas las películas de Documentary con
duración conocida. La media incluye todos los documentales, sin restringir su rating ni
rental_duration y aunque carezcan de copias. Para cumplir la condición basta haber
alquilado cada título una vez, en cualquier tienda y con independencia de que el alquiler
esté devuelto. Las repeticiones de un mismo título no compensan la falta de otro. Si
no existe ninguna película que reúna esas condiciones, no muestres clientes. Muestra
customer_id, first_name y last_name, una vez por cliente, ordenados por customer_id.
*/
select category_Id, name from category;

with lista_documentales as
(
Select film_id
from film
join film_category using (film_id)
where rating like 'NC-17' and category_id = 6 and rental_duration = 6 and length > (select avg(length) from film join film_category using(film_id) where category_id = 6)
)

Select c.customer_id, first_name, last_name
from customer c
join rental r on c.customer_id = r.customer_id
join inventory i on r.inventory_id = i.inventory_id
join film f on i.film_id = f.film_id
join lista_documentales ld on  ld.film_id = f.film_id
group by customer_id
having count(distinct ld.film_id) = (Select count(*) from lista_documentales)
order by customer_id;

/*
Ejercicio 10
Obtén las categorías que cumplan ambas condiciones: su número medio de alquileres
por película es estrictamente superior al número medio de alquileres por película de
todo el catálogo, y contienen al menos una película cuya rental_rate sea estrictamente
superior a la tarifa media de todo el catálogo. En ambas medias de alquileres, incluye
con cero los títulos sin alquileres y cuenta cada rental_id una vez, sin distinguir tienda
ni estado de devolución. La media global usa todas las películas, también las que no
tienen categoría. Una película que pertenezca a varias categorías participa una vez en
cada una. Excluye las categorías sin películas. En la media de tarifas ignora los valores
nulos; una tarifa nula no cumple la segunda condición. Muestra category_id, name y
media_alquileres, sin redondear antes de comparar. Muestra una fila por categoría,
ordenada por media_alquileres descendente y category_id ascendente.
*/

with media as
(
select title, count(rental_id)
from rental r
left join inventory i on r.inventory_id = i.inventory_id
left join film f on i.film_id = f.flm_id
group by f.film_id
)
select c.category_id, name, avg(r.rental_id) as media_alquileres
from category c
join film_category fc on c.category_id = fc.category_id
join film f on fc.film_id = f.film_id
join inventory i on f.film_id = i.film_id
join rental r on i.inventory_id = r.inventory_id
where rental_rate > (select avg(rental_rate)from film)
group by c.category_id;

select title, count(rental_id)
from rental r
left join inventory i on r.inventory_id = i.inventory_id
left join film f on i.film_id = f.film_id
group by title 
having count(rental_id) < 5;