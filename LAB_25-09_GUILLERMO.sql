-- Crear la base de datos
CREATE DATABASE Restaurante;

USE Restaurante;

-- Crear tabla de ventas
CREATE TABLE sales (
    customer_id VARCHAR(10),   -- ID del cliente
    order_date DATE,           -- Fecha de la orden
    product_id INT             -- Producto comprado
);

-- Insertar datos en la tabla ventas
INSERT INTO sales (customer_id, order_date, product_id) VALUES
('A', '2021-01-01', 1),
('A', '2021-01-01', 2),
('A', '2021-01-07', 2),
('A', '2021-01-10', 3),
('A', '2021-01-11', 3),
('A', '2021-01-11', 3),
('B', '2021-01-01', 2),
('B', '2021-01-02', 2),
('B', '2021-01-04', 1),
('B', '2021-01-11', 1),
('B', '2021-01-16', 3),
('B', '2021-02-01', 3),
('C', '2021-01-01', 3),
('C', '2021-01-01', 3),
('C', '2021-01-07', 3);

-- Crear tabla del menú
CREATE TABLE menu (
    product_id INT,
    product_name VARCHAR(50),  -- Nombre del producto
    price INT                   -- Precio
);

-- Insertar datos en la tabla menú
INSERT INTO menu (product_id, product_name, price) VALUES
(1, 'sushi', 10),
(2, 'curry', 15),
(3, 'ramen', 12);

-- Crear tabla de miembros
CREATE TABLE members (
    customer_id VARCHAR(10),
    join_date DATE             -- Fecha en que el cliente se hizo miembro
);

-- Insertar datos en la tabla miembros
INSERT INTO members (customer_id, join_date) VALUES
('A', '2021-01-07'),
('B', '2021-01-09');


-- 1. Cantidad total que gastó cada cliente
SELECT s.customer_id, SUM(m.price) AS total_gastado
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id;

-- 2. Días que cada cliente visitó el restaurante
SELECT customer_id, COUNT(DISTINCT order_date) AS dias_visitados
FROM sales
GROUP BY customer_id;

-- 3. Primer artículo comprado por cada cliente
SELECT s.customer_id, m.product_name, s.order_date
FROM sales s
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MIN(order_date)
    FROM sales
    WHERE customer_id = s.customer_id
)
ORDER BY s.customer_id;

-- 4. Artículo más comprado y cuántas veces
SELECT m.product_name, COUNT(*) AS veces_comprado
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY veces_comprado DESC
LIMIT 1;

-- 5. Artículo más popular por cliente
SELECT s.customer_id, m.product_name, COUNT(*) AS veces_comprado
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id, m.product_name
HAVING COUNT(*) = (
    SELECT MAX(cnt)
    FROM (
        SELECT COUNT(*) AS cnt
        FROM sales s2
        WHERE s2.customer_id = s.customer_id
        GROUP BY s2.product_id
    ) AS sub
);

-- 6. Primer artículo comprado después de ser miembro
SELECT s.customer_id, m.product_name, s.order_date
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MIN(order_date)
    FROM sales
    WHERE customer_id = s.customer_id
    AND order_date >= mem.join_date
);

-- 7. Artículo comprado justo antes de ser miembro
SELECT s.customer_id, m.product_name, s.order_date
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MAX(order_date)
    FROM sales
    WHERE customer_id = s.customer_id
    AND order_date < mem.join_date
);

-- 8. Total de artículos y gasto antes de ser miembro
SELECT s.customer_id, COUNT(*) AS total_articulos, SUM(m.price) AS total_gastado
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date < mem.join_date
GROUP BY s.customer_id;

-- 9. Puntos básicos (Sushi = 2x puntos)
SELECT s.customer_id,
       SUM(CASE 
             WHEN m.product_name = 'sushi' THEN m.price * 20
             ELSE m.price * 10
           END) AS puntos
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date >= mem.join_date
GROUP BY s.customer_id;

-- 10. Puntos con primera semana doble para todo
SELECT s.customer_id,
       SUM(
           CASE
               -- Primera semana (incluye fecha de ingreso)
               WHEN s.order_date BETWEEN mem.join_date AND DATE_ADD(mem.join_date, INTERVAL 6 DAY)
                   THEN m.price * 20
               -- Sushi después de la primera semana
               WHEN m.product_name = 'sushi' THEN m.price * 20
               -- Otros productos después de la primera semana
               ELSE m.price * 10
           END
       ) AS puntos
FROM sales s
JOIN members mem ON s.customer_id = mem.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date >= mem.join_date
  AND s.order_date <= '2021-01-31'
GROUP BY s.customer_id;
