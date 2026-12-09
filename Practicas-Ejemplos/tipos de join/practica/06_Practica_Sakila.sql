use sakila;

-- 21. Copias en la tienda 1.

SELECT 
    f.film_id AS id_película,
    f.title AS película,
    f.rating AS clasificacion,
    COUNT(i.inventory_id) AS num_copias
FROM
    film f
        LEFT JOIN
    inventory i ON f.film_id = i.film_id AND store_id = 1
WHERE
    rating LIKE 'PG' OR rating LIKE 'PG-13'
GROUP BY f.film_id
HAVING COUNT(i.inventory_id) < 3
ORDER BY num_copias ASC , película ASC;

-- para filtrar el resultado antes de fusionar las tablas debes de filtrar en el ON.
-- para despues de haber fusionado puedo fusionar en el WHERE.

-- 22. Películas sin copias en la tienda 2.

SELECT 
    f.film_id AS id_película,
    f.title AS película,
    f.length AS duracion,
    COUNT(i.inventory_id) AS num_copias
FROM
    inventory i
        RIGHT JOIN
    film f ON f.film_id = i.film_id AND store_id = 2
WHERE
    length >= 120
GROUP BY f.film_id , title
HAVING COUNT(inventory_id) = 0
ORDER BY title ASC;

-- 23. Clientes de la tienda 1 con pocos alquileres.

SELECT 
    c.customer_id,
    CONCAT(first_name, ' ', last_name) AS cliente,
    COUNT(rental_id) AS num_alquileres
FROM
    customer c
        LEFT JOIN
    rental r ON c.customer_id = r.customer_id
        AND YEAR(rental_date) = 2005
        AND MONTH(rental_date) = 05
WHERE
    c.store_id = 1 AND active = 1
GROUP BY c.customer_id
HAVING COUNT(rental_id) < 3;

-- Necesito que me explique bien cuando tengo que filtrar donde algun truco alguna pregunta que hacerme antes de filtrar o algo
-- porque no entiendo donde tengo que poner los filtros lo hago y despues voy cambiandolos hasta que me da el resultado y eso no esta bien.

-- 24 Pagos de clientes de la tienda 2.

SELECT 
    c.customer_id AS id_cliente,
    c.first_name AS nombre,
    c.last_name AS apellido,
    COUNT(payment_id) AS num_pagos,
    SUM(amount) AS cantidad_total
FROM
    payment p
        RIGHT JOIN
    customer c ON p.customer_id = c.customer_id
        AND active = 1
WHERE
    store_id = 2 AND amount >= 6.00
GROUP BY c.customer_id
HAVING COUNT(payment_id) >= 5
ORDER BY COUNT(payment_id) DESC , c.customer_id ASC;

-- 25. Copias y alquileres en la tienda 1

SELECT 
    f.film_id,
    title AS película,
    COUNT(i.inventory_id) AS num_copias,
    SUM(r.rental_id)
FROM
    film f
        LEFT JOIN
    inventory i ON f.film_id = i.film_id AND store_id = 1
        LEFT JOIN
    rental r ON i.inventory_id = r.inventory_id
        AND YEAR(rental_date) = 2005
    
    AND MONTH(rental_date) = 5
WHERE
    rating LIKE 'PG-13' AND f.length >= 90
GROUP BY f.film_id;

-- 26. Actores en películas de clasificación R

SELECT a.actor_id, first_name, last_name, count(rating) as num_peliculas
from actor a
left join film_actor fa on a.actor_id = fa.actor_id
left join film f on fa.film_id = f.film_id
where f.rating = 'R'
group by actor_id, first_name, last_name;


-- 27 Alquileres y pagos de películas R en la tienda 2

-- no puedo hacerla