-- Archivo: indices.sql
-- Descripción: Creación de índices y análisis con EXPLAIN
USE ecommerce_practica;

-- ============================================
-- Crear índices compuestos
-- ============================================
CREATE INDEX idx_clientes_nombre_direccion ON Clientes(nombre);

CREATE INDEX idx_productos_nombre_precio ON Productos(nombre, precio);

-- ============================================
-- Crear índices FULLTEXT
-- ============================================
ALTER TABLE Clientes ADD FULLTEXT INDEX ft_clientes_direccion (direccion);

ALTER TABLE Productos ADD FULLTEXT INDEX ft_productos_nombre (nombre);

-- ============================================
-- Analizar consultas con índices compuestos
-- ============================================
EXPLAIN SELECT * FROM Clientes WHERE nombre LIKE 'Cliente_%' AND direccion LIKE '%Ciudad A%';

EXPLAIN SELECT * FROM Productos WHERE nombre LIKE 'Producto_%' AND precio BETWEEN 100 AND 500;

-- ============================================
-- Analizar consultas con índices FULLTEXT
-- ============================================
EXPLAIN SELECT * FROM Clientes WHERE MATCH(direccion) AGAINST('Ciudad');

EXPLAIN SELECT * FROM Productos WHERE MATCH(nombre) AGAINST('Producto');

-- ============================================
-- Analizar consultas con JOIN
-- ============================================
EXPLAIN SELECT c.nombre, p.fecha_pedido, p.monto_total
FROM Clientes c
JOIN Pedidos p ON c.id_cliente = p.id_cliente
WHERE c.nombre LIKE 'Cliente_%';

EXPLAIN SELECT p.nombre AS producto, m.nombre AS marca
FROM Productos p
JOIN Marcas m ON p.id_marca = m.id_marca
WHERE p.precio > 500;
