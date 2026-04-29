--3. Creación de las Vistas
--Vista 1: Vista_ClientesPedidos

CREATE VIEW Vista_ClientesPedidos AS
SELECT 
    C.nombre AS Cliente,
    P.id_pedido AS Pedido_ID,
    E.estado AS Estado_Pedido,
    P.fecha_pedido AS Fecha_Pedido
FROM Clientes C
JOIN Pedidos P ON C.id_cliente = P.id_cliente
JOIN Estado_Pedido E ON P.id_estado_pedido = E.id_estado_pedido;


--Vista 2: Vista_ProductosCategorias

CREATE VIEW Vista_ProductosCategorias AS
SELECT 
    P.id_producto AS Producto_ID,
    P.nombre AS Producto,
    M.nombre AS Categoria
FROM Productos P
LEFT JOIN Marcas M ON P.id_marca = M.id_marca;


---Vista 3: Vista_FacturasPagos
CREATE VIEW Vista_FacturasPagos AS
SELECT 
    F.id_factura AS Factura_ID,
    F.monto_total AS Monto_Factura,
    EP.estatus AS Estado_Factura,
    MP.metodo AS Metodo_Pago
FROM Facturas F
LEFT JOIN Pagos P ON F.id_factura = P.id_factura
LEFT JOIN Metodos_Pago MP ON P.id_metodo_pago = MP.id_metodo_pago
LEFT JOIN Estatus_Pago EP ON F.id_estatus_pago = EP.id_estatus_pago;


--Vista 4: Vista_PedidosProductos
CREATE VIEW Vista_PedidosProductos AS
SELECT 
    P.id_pedido AS Pedido_ID,
    PR.id_producto AS Producto_ID,
    PR.nombre AS Producto,
    PR.stock AS Cantidad_Comprada
FROM Pedidos P
JOIN Productos PR ON P.id_pedido = PR.id_producto;


--4. Resolución de Problemas
--Problema 1: Reporte de Clientes con sus Pedidos
SELECT * FROM Vista_ClientesPedidos;

--Problema 2: Productos y sus Categorías
SELECT * FROM Vista_ProductosCategorias;

--Problema 3: Facturas con sus Métodos de Pago
SELECT * FROM Vista_FacturasPagos;

--Problema 4: Reporte de Pedidos con Productos
SELECT * FROM Vista_PedidosProductos;

--Problema 5: Reporte Completo de Ventas
SELECT 
    c.Cliente,
    p.Pedido_ID,
    pr.Producto,
    f.Monto_Factura,
    f.Metodo_Pago
FROM Vista_ClientesPedidos c
INNER JOIN Vista_PedidosProductos p ON c.Pedido_ID = p.Pedido_ID
INNER JOIN Vista_ProductosCategorias pr ON p.Producto_ID = pr.Producto_ID
INNER JOIN Vista_FacturasPagos f ON c.Pedido_ID = f.Factura_ID;