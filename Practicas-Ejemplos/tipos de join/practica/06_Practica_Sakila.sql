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

Select c.customer_id as id_cliente, c.first_name as nombre, c.last_name as apellido, count(payment_id) as num_pagos, sum(amount) as cantidad_total
from payment p
right join customer c on  p.customer_id = c.customer_id and active = 1
where store_id = 2  and amount >= 6.00
group by c.customer_id;