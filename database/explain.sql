-- Archivo: explain.sql
-- Descripción: Consultas con EXPLAIN para analizar el rendimiento de queries
USE ecommerce_practica;

-- ============================================
-- EXPLAIN básicos
-- ============================================
EXPLAIN SELECT * FROM Clientes WHERE id_cliente < 10;

EXPLAIN SELECT * FROM Clientes;

EXPLAIN SELECT * FROM Clientes WHERE nombre LIKE 'Cliente_%' AND direccion LIKE '%Ciudad A%';

EXPLAIN SELECT * FROM Productos WHERE nombre LIKE 'Producto_%';
SELECT * FROM Productos WHERE nombre LIKE 'Producto_%';

-- ============================================
-- EXPLAIN con JOIN entre Clientes y Pedidos
-- ============================================
EXPLAIN SELECT c.nombre, p.fecha_pedido, p.monto_total
FROM Clientes c
JOIN Pedidos p ON c.id_cliente = p.id_cliente
WHERE c.nombre LIKE 'Cliente_%';

-- EXPLAIN con JOIN entre Productos y Marcas
EXPLAIN SELECT p.nombre AS producto, m.nombre AS marca
FROM Productos p
JOIN Marcas m ON p.id_marca = m.id_marca
WHERE p.precio > 500;

-- ============================================
-- EXPLAIN con INNER JOIN
-- ============================================
EXPLAIN SELECT c.nombre AS cliente, p.fecha_pedido, p.monto_total
FROM Clientes c
INNER JOIN Pedidos p ON c.id_cliente = p.id_cliente
WHERE c.nombre LIKE 'Ana%';

-- ============================================
-- EXPLAIN con LEFT JOIN
-- ============================================
EXPLAIN SELECT c.nombre AS cliente, p.fecha_pedido, p.monto_total
FROM Clientes c
LEFT JOIN Pedidos p ON c.id_cliente = p.id_cliente
WHERE p.fecha_pedido IS NULL;

-- ============================================
-- EXPLAIN con RIGHT JOIN
-- ============================================
EXPLAIN SELECT p.id_pedido, p.fecha_pedido, c.nombre AS cliente
FROM Pedidos p
RIGHT JOIN Clientes c ON p.id_cliente = c.id_cliente
WHERE c.email LIKE '%gmail.com';

-- ============================================
-- EXPLAIN con JOIN entre tres tablas
-- ============================================
EXPLAIN SELECT c.nombre AS cliente, p.fecha_pedido, f.monto_total AS factura
FROM Clientes c
INNER JOIN Pedidos p ON c.id_cliente = p.id_cliente
INNER JOIN Facturas f ON p.id_pedido = f.id_pedido
WHERE f.monto_total > 500;

-- ============================================
-- EXPLAIN con JOIN y filtros complejos
-- ============================================
EXPLAIN SELECT c.nombre AS cliente, p.fecha_pedido, f.monto_total AS factura, m.nombre AS metodo_pago
FROM Clientes c
INNER JOIN Pedidos p ON c.id_cliente = p.id_cliente
INNER JOIN Facturas f ON p.id_pedido = f.id_pedido
INNER JOIN Pagos pg ON f.id_factura = pg.id_factura
INNER JOIN Metodos_Pago m ON pg.id_metodo_pago = m.id_metodo_pago
WHERE f.monto_total BETWEEN 100 AND 1000 AND m.metodo = 'Tarjeta de crédito';

-- ============================================
-- EXPLAIN con JOIN y agregaciones
-- ============================================
EXPLAIN SELECT c.nombre AS cliente, COUNT(p.id_pedido) AS total_pedidos, SUM(f.monto_total) AS total_facturado
FROM Clientes c
INNER JOIN Pedidos p ON c.id_cliente = p.id_cliente
INNER JOIN Facturas f ON p.id_pedido = f.id_pedido
GROUP BY c.nombre
HAVING total_facturado > 1000;

-- ============================================
-- EXPLAIN con JOIN y subconsultas
-- ============================================
EXPLAIN SELECT c.nombre AS cliente, p.fecha_pedido, f.monto_total AS factura
FROM Clientes c
INNER JOIN Pedidos p ON c.id_cliente = p.id_cliente
INNER JOIN Facturas f ON p.id_pedido = f.id_pedido
WHERE f.monto_total > (
    SELECT AVG(f2.monto_total)
    FROM Facturas f2
);

-- ============================================
-- EXPLAIN con CROSS JOIN
-- ============================================
EXPLAIN SELECT c.nombre AS cliente, m.nombre AS marca
FROM Clientes c
CROSS JOIN Marcas m;

-- ============================================
-- EXPLAIN con NATURAL JOIN
-- ============================================
EXPLAIN SELECT p.id_pedido, p.fecha_pedido, f.monto_total
FROM Pedidos p
NATURAL JOIN Facturas;

-- ============================================
-- Fin del archivo
-- ============================================
