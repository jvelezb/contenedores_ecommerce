DELIMITER //
CREATE PROCEDURE CalcularTotalVentasPorCliente(IN idCliente INT, OUT totalVentas DECIMAL(10,2))
BEGIN
    SELECT SUM(F.monto_total) INTO totalVentas
    FROM Facturas F
    JOIN Pedidos P ON F.id_pedido = P.id_pedido
    WHERE P.id_cliente = idCliente;
END //
DELIMITER ;


CALL CalcularTotalVentasPorCliente(1, @totalVentas);
SELECT @totalVentas AS TotalVentas;


DELIMITER //
CREATE FUNCTION CalcularPrecioConDescuento(precio DECIMAL(10,2), descuento DECIMAL(5,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN precio - (precio * descuento / 100 );
END ;
//
DELIMITER ;

SELECT CalcularPrecioConDescuento(100, 10) AS PrecioFinal;




DELIMITER //
CREATE PROCEDURE ActualizarEstadoPedido(IN idPedido INT, IN nuevoEstado INT, OUT estadoAnterior VARCHAR(50))
BEGIN
    SELECT E.estado INTO estadoAnterior
    FROM Estado_Pedido E
    JOIN Pedidos P ON P.id_estado_pedido = E.id_estado_pedido
    WHERE P.id_pedido = idPedido;

    UPDATE Pedidos
    SET id_estado_pedido = nuevoEstado
    WHERE id_pedido = idPedido;
END //
DELIMITER ;


CALL ActualizarEstadoPedido(1, 2, @estadoAnterior);
SELECT @estadoAnterior AS EstadoAnterior;


DELIMITER //
CREATE PROCEDURE RegistrarTotalVentas()
BEGIN
    DECLARE totalVentas DECIMAL(10,2);
    
    SELECT SUM(monto_total) INTO totalVentas
    FROM Facturas;

    SET @totalVentas = totalVentas;
END //
DELIMITER ;


CALL RegistrarTotalVentas();
SELECT @totalVentas AS TotalVentasRegistradas;



DELIMITER //
CREATE PROCEDURE ValidarStockProducto(IN idProducto INT, IN cantidad INT, OUT mensaje VARCHAR(50))
BEGIN
    DECLARE stockActual INT;

    SELECT stock INTO stockActual
    FROM Productos
    WHERE id_producto = idProducto;

    IF stockActual >= cantidad THEN
        SET mensaje = 'Stock suficiente';
    ELSE
        SET mensaje = 'Stock insuficiente';
    END IF;
END //
DELIMITER ;


CALL ValidarStockProducto(1, 20, @mensaje);
SELECT @mensaje AS ResultadoValidacion;



DELIMITER //
CREATE PROCEDURE RegistrarPagoSeguro(IN idFactura INT, IN monto DECIMAL(10,2), IN idMetodoPago INT)
BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        INSERT INTO LogErrores (mensaje, fecha) VALUES ('Error al registrar el pago', NOW());
    END;

    INSERT INTO Pagos (id_factura, fecha, id_metodo_pago, monto_total)
    VALUES (idFactura, NOW(), idMetodoPago, monto);
END //
DELIMITER ;



-- ============================================
-- Tabla Detalle_Pedido
-- ============================================
CREATE TABLE Detalle_Pedido (
    id_detalle_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES Pedidos(id_pedido),
    FOREIGN KEY (id_producto) REFERENCES Productos(id_producto)
);


DELIMITER //

CREATE TRIGGER ActualizarStock AFTER INSERT ON Detalle_Pedido
FOR EACH ROW
BEGIN
    UPDATE Productos
    SET stock = stock - NEW.cantidad
    WHERE id_producto = NEW.id_producto;
END;
//

DELIMITER ;


INSERT INTO Pedidos (id_cliente, fecha_pedido, id_estado_pedido, monto_total)
VALUES (1, '2023-10-15', 1, 100.00);

INSERT INTO Detalle_Pedido (id_pedido, id_producto, cantidad)
VALUES (1, 1, 5); -- Pedido de 5 unidades del producto con id_producto = 1

SELECT * FROM Productos WHERE id_producto = 1;




SET GLOBAL event_scheduler = ON;
DELIMITER //

CREATE EVENT LimpiarPedidosAntiguos
ON SCHEDULE EVERY 1 DAY
DO
BEGIN
    -- Delete child rows first to respect foreign key constraints
    DELETE dp FROM Detalle_Pedido dp
    INNER JOIN Pedidos p ON dp.id_pedido = p.id_pedido
    WHERE p.fecha_pedido < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);

    DELETE FROM Pedidos WHERE fecha_pedido < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
END;
//

DELIMITER ;




-- Ejemplo: Uso de Cursores para Actualizar el Stock de Productos
-- Propósito:
-- Supongamos que queremos ajustar el stock de los productos en la tabla Productos
-- basado en un pedido registrado en la tabla Detalle_Pedido.
-- Usaremos un cursor para iterar sobre los productos en el pedido y actualizar su stock.

DELIMITER //

CREATE PROCEDURE ActualizarStockPorPedido(IN pedido_id INT)
BEGIN
    -- Declaración de variables para el cursor
    DECLARE producto_id INT;
    DECLARE cantidad INT;
    DECLARE fin_cursor INT DEFAULT 0;

    -- Declaración del cursor
    DECLARE cursor_productos CURSOR FOR
        SELECT id_producto, cantidad
        FROM Detalle_Pedido
        WHERE id_pedido = pedido_id;

    -- Declaración de manejador del fin del cursor
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET fin_cursor = 1;

    -- Abrir el cursor
    OPEN cursor_productos;

    -- Iterar sobre los productos en el pedido
    REPEAT
        FETCH cursor_productos INTO producto_id, cantidad;

        IF NOT fin_cursor THEN
            -- Validar que el stock sea suficiente antes de actualizar
            IF (SELECT stock FROM Productos WHERE id_producto = producto_id) >= cantidad THEN
                -- Actualizar el stock del producto
                UPDATE Productos
                SET stock = stock - cantidad
                WHERE id_producto = producto_id;
            ELSE
                -- Generar error si el stock es insuficiente
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente para el producto';
            END IF;
        END IF;
    UNTIL fin_cursor END REPEAT;

    -- Cerrar el cursor
    CLOSE cursor_productos;
END;
//

DELIMITER ;


CALL ActualizarStockPorPedido(2);