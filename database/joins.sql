--Ejercicios con JOIN
--1. Obtener los nombres de los clientes que han realizado pedidos y el estado de esos pedidos
SELECT C.nombre AS cliente, E.estado AS estado_pedido
FROM Clientes C
JOIN Pedidos P ON C.id_cliente = P.id_cliente
JOIN Estado_Pedido E ON P.id_estado_pedido = E.id_estado_pedido;

--2. Listar los productos junto con las marcas a las que pertenecen
SELECT P.nombre AS producto, M.nombre AS marca
FROM Productos P
JOIN Marcas M ON P.id_marca = M.id_marca;

--3. Obtener los datos de los proveedores que suministran productos
SELECT DISTINCT Pr.id_proveedor, Pr.nombre AS proveedor, Pr.email, Pr.telefono, Pr.direccion
FROM Proveedores Pr
JOIN Productos_Proveedores PP ON Pr.id_proveedor = PP.id_proveedor;
--Ejercicios con LEFT JOIN
--4. Listar todos los clientes y sus pedidos, incluso si no tienen pedidos
SELECT C.nombre AS cliente, P.id_pedido, P.fecha_pedido, P.monto_total
FROM Clientes C
LEFT JOIN Pedidos P ON C.id_cliente = P.id_cliente;
--5. Obtener una lista de productos y sus marcas, incluyendo los productos que no tienen marca asignada
SELECT P.nombre AS producto, M.nombre AS marca
FROM Productos P
LEFT JOIN Marcas M ON P.id_marca = M.id_marca;
--6. Listar las facturas y sus pagos, incluyendo las facturas que no tienen pagos registrados
SELECT F.id_factura, F.fecha_factura, F.monto_total AS monto_factura, P.id_pago, P.monto_total AS monto_pago
FROM Facturas F
LEFT JOIN Pagos P ON F.id_factura = P.id_factura;

--Ejercicios con RIGHT JOIN
--7. Listar todas las marcas y los productos que pertenecen a ellas, incluyendo las marcas que no tienen productos
SELECT M.nombre AS marca, P.nombre AS producto
FROM Marcas M
RIGHT JOIN Productos P ON M.id_marca = P.id_marca;
--8. Obtener los datos de todos los proveedores y los productos que suministran, incluyendo los proveedores que no suministran productos
SELECT Pr.nombre AS proveedor, P.nombre AS producto
FROM Proveedores Pr
RIGHT JOIN Productos_Proveedores PP ON Pr.id_proveedor = PP.id_proveedor
LEFT JOIN Productos P ON PP.id_producto = P.id_producto;
--Ejercicios con FULL OUTER JOIN
--9. Listar todos los clientes y sus pedidos, incluyendo clientes sin pedidos y pedidos sin clientes
SELECT C.nombre AS cliente, P.id_pedido, P.fecha_pedido, P.monto_total
FROM Clientes C
FULL OUTER JOIN Pedidos P ON C.id_cliente = P.id_cliente;
--10. Obtener los datos de las facturas y sus pagos, incluyendo las facturas sin pagos y los pagos sin facturas
SELECT F.id_factura, F.fecha_factura, F.monto_total AS monto_factura, P.id_pago, P.monto_total AS monto_pago
FROM Facturas F
FULL OUTER JOIN Pagos P ON F.id_factura = P.id_factura;
--Ejercicios con CROSS JOIN
--11. Generar una lista de todas las combinaciones posibles entre clientes y productos
SELECT C.nombre AS cliente, P.nombre AS producto
FROM Clientes C
CROSS JOIN Productos P;
--12. Crear una lista de todas las combinaciones posibles entre usuarios y roles
SELECT U.nombre AS usuario, R.nombre AS rol
FROM Usuarios U
CROSS JOIN Roles R;
--Ejercicios combinados
--13. Obtener el nombre de los clientes que han realizado pedidos y las facturas asociadas a esos pedidos
SELECT C.nombre AS cliente, P.id_pedido, F.id_factura, F.monto_total AS monto_factura
FROM Clientes C
JOIN Pedidos P ON C.id_cliente = P.id_cliente
JOIN Facturas F ON P.id_pedido = F.id_pedido;
--14. Listar los productos con sus marcas y los proveedores que los suministran
SELECT P.nombre AS producto, M.nombre AS marca, Pr.nombre AS proveedor
FROM Productos P
LEFT JOIN Marcas M ON P.id_marca = M.id_marca
LEFT JOIN Productos_Proveedores PP ON P.id_producto = PP.id_producto
LEFT JOIN Proveedores Pr ON PP.id_proveedor = Pr.id_proveedor;
--15. Listar los métodos de pago y las facturas asociadas, incluyendo métodos de pago sin facturas
SELECT MP.metodo AS metodo_pago, F.id_factura, F.monto_total AS monto_factura
FROM Metodos_Pago MP
LEFT JOIN Pagos P ON MP.id_metodo_pago = P.id_metodo_pago
LEFT JOIN Facturas F ON P.id_factura = F.id_factura;
--16. Obtener el número total de pedidos realizados por cada cliente
SELECT C.nombre AS cliente, COUNT(P.id_pedido) AS total_pedidos
FROM Clientes C
LEFT JOIN Pedidos P ON C.id_cliente = P.id_cliente
GROUP BY C.id_cliente;

--17. Listar los productos que tienen un stock bajo (menor a 10 unidades) y sus marcas
SELECT P.nombre AS producto, P.stock, M.nombre AS marca
FROM Productos P
LEFT JOIN Marcas M ON P.id_marca = M.id_marca
WHERE P.stock < 10;

--18. Obtener el monto total de las facturas pagadas por método de pago
SELECT MP.metodo AS metodo_pago, SUM(P.monto_total) AS total_pagado
FROM Metodos_Pago MP
JOIN Pagos P ON MP.id_metodo_pago = P.id_metodo_pago
GROUP BY MP.id_metodo_pago;
--19. Listar todos los usuarios y sus roles junto con los pedidos que han gestionado
SELECT U.nombre AS usuario, R.nombre AS rol, P.id_pedido, P.fecha_pedido
FROM Usuarios U
JOIN Roles R ON U.id_rol = R.id_rol
LEFT JOIN Pedidos P ON U.id_usuario = P.id_cliente;
--20. Generar una lista con los proveedores y los productos que suministran, incluyendo los productos sin proveedor
SELECT Pr.nombre AS proveedor, P.nombre AS producto
FROM Proveedores Pr
RIGHT JOIN Productos_Proveedores PP ON Pr.id_proveedor = PP.id_proveedor
RIGHT JOIN Productos P ON PP.id_producto = P.id_producto;
--Información adicional
--21. Listar los nombres de los clientes, el estado de sus pedidos y el estado de las facturas asociadas
SELECT C.nombre AS cliente, EP.estado AS estado_pedido, EPg.estatus AS estado_factura
FROM Clientes C
JOIN Pedidos P ON C.id_cliente = P.id_cliente
JOIN Estado_Pedido EP ON P.id_estado_pedido = EP.id_estado_pedido
LEFT JOIN Facturas F ON P.id_pedido = F.id_pedido
LEFT JOIN Estatus_Pago EPg ON F.id_estatus_pago = EPg.id_estatus_pago;
--22. Mostrar el nombre de los productos, la marca a la que pertenecen y los proveedores que los suministran
SELECT P.nombre AS producto, M.nombre AS marca, Pr.nombre AS proveedor
FROM Productos P
LEFT JOIN Marcas M ON P.id_marca = M.id_marca
LEFT JOIN Productos_Proveedores PP ON P.id_producto = PP.id_producto
LEFT JOIN Proveedores Pr ON PP.id_proveedor = Pr.id_proveedor;
--23. Listar el nombre de los clientes, el monto de las facturas y el método de pago utilizado
SELECT C.nombre AS cliente, F.monto_total AS monto_factura, MP.metodo AS metodo_pago
FROM Clientes C
JOIN Pedidos P ON C.id_cliente = P.id_cliente
JOIN Facturas F ON P.id_pedido = F.id_pedido
LEFT JOIN Pagos Pg ON F.id_factura = Pg.id_factura
LEFT JOIN Metodos_Pago MP ON Pg.id_metodo_pago = MP.id_metodo_pago;

--24. Mostrar el nombre de los usuarios (empleados), los pedidos que gestionaron y los nombres de los clientes que realizaron esos pedidos
SELECT U.nombre AS usuario, P.id_pedido, C.nombre AS cliente
FROM Usuarios U
JOIN Pedidos P ON U.id_usuario = P.id_cliente
JOIN Clientes C ON P.id_cliente = C.id_cliente;

--25. Listar los productos suministrados por proveedores y el monto total de las facturas que incluyen esos productos
SELECT P.nombre AS producto, Pr.nombre AS proveedor, SUM(F.monto_total) AS total_facturado
FROM Productos P
JOIN Productos_Proveedores PP ON P.id_producto = PP.id_producto
JOIN Proveedores Pr ON PP.id_proveedor = Pr.id_proveedor
JOIN Pedidos Pe ON P.id_producto = Pe.id_pedido
JOIN Facturas F ON Pe.id_pedido = F.id_pedido
GROUP BY P.id_producto, Pr.id_proveedor;