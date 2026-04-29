-- Stored procedures for the Dashboard
USE ecommerce_practica;

DELIMITER //

-- Returns all dashboard stats in a single call
CREATE PROCEDURE ObtenerEstadisticasDashboard(
    OUT p_total_productos INT,
    OUT p_total_clientes INT,
    OUT p_total_pedidos INT,
    OUT p_pedidos_pendientes INT,
    OUT p_ingresos_totales DECIMAL(12,2)
)
BEGIN
    SELECT COUNT(*) INTO p_total_productos FROM Productos;
    SELECT COUNT(*) INTO p_total_clientes FROM Clientes;
    SELECT COUNT(*) INTO p_total_pedidos FROM Pedidos;

    SELECT COUNT(*) INTO p_pedidos_pendientes
    FROM Pedidos p
    JOIN Estado_Pedido ep ON p.id_estado_pedido = ep.id_estado_pedido
    WHERE ep.estado = 'Pendiente';

    SELECT COALESCE(SUM(monto_total), 0) INTO p_ingresos_totales FROM Pagos;
END //

-- Returns top N clients by total spent
CREATE PROCEDURE ObtenerTopClientes(IN p_limit INT)
BEGIN
    SELECT c.id_cliente, c.nombre, c.email,
           COUNT(p.id_pedido) AS total_pedidos,
           COALESCE(SUM(p.monto_total), 0) AS total_gastado
    FROM Clientes c
    LEFT JOIN Pedidos p ON c.id_cliente = p.id_cliente
    GROUP BY c.id_cliente, c.nombre, c.email
    ORDER BY total_gastado DESC
    LIMIT p_limit;
END //

-- Returns sales summary by payment method
CREATE PROCEDURE ObtenerVentasPorMetodoPago()
BEGIN
    SELECT mp.metodo,
           COUNT(pg.id_pago) AS total_pagos,
           COALESCE(SUM(pg.monto_total), 0) AS monto_total
    FROM Metodos_Pago mp
    LEFT JOIN Pagos pg ON mp.id_metodo_pago = pg.id_metodo_pago
    GROUP BY mp.id_metodo_pago, mp.metodo
    ORDER BY monto_total DESC;
END //

-- Returns order count grouped by status
CREATE PROCEDURE ObtenerPedidosPorEstado()
BEGIN
    SELECT ep.estado, COUNT(p.id_pedido) AS total
    FROM Estado_Pedido ep
    LEFT JOIN Pedidos p ON ep.id_estado_pedido = p.id_estado_pedido
    GROUP BY ep.id_estado_pedido, ep.estado;
END //

DELIMITER ;
