-- Creación de la base de datos
CREATE DATABASE IF NOT EXISTS ecommerce_practica;
USE ecommerce_practica;

-- Creación de tablas
-- Tabla Clientes
CREATE TABLE Clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefono VARCHAR(15),
    direccion TEXT
);

-- Tabla Marcas
CREATE TABLE Marcas (
    id_marca INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

-- Tabla Proveedores
CREATE TABLE Proveedores (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    telefono VARCHAR(15),
    direccion TEXT
);

-- Tabla Productos
CREATE TABLE Productos (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL,
    id_marca INT,
    FOREIGN KEY (id_marca) REFERENCES Marcas(id_marca)
);

-- Tabla Métodos de Pago (Normalización)
CREATE TABLE Metodos_Pago (
    id_metodo_pago INT AUTO_INCREMENT PRIMARY KEY,
    metodo VARCHAR(50) NOT NULL UNIQUE
);


-- Crear la tabla Roles
CREATE TABLE Roles (
    id_rol INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

-- Tabla Usuarios nombre, email, contraseña, rol
CREATE TABLE Usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    contrasena CHAR(60) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    id_rol INT NOT NULL,
    FOREIGN KEY (id_rol) REFERENCES Roles(id_rol)
);
CREATE TABLE Estado_Pedido (
    id_estado_pedido INT AUTO_INCREMENT PRIMARY KEY,
    estado VARCHAR(50) NOT NULL
);

-- Tabla Estatus de Pago (Normalización)
CREATE TABLE Estatus_Pago (
    id_estatus_pago INT AUTO_INCREMENT PRIMARY KEY,
    estatus VARCHAR(50) NOT NULL UNIQUE
);



CREATE TABLE Pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    fecha_pedido DATE NOT NULL,
    id_estado_pedido INT NOT NULL,
    monto_total DECIMAL(10, 2),
    FOREIGN KEY (id_cliente) REFERENCES Clientes(id_cliente),
    FOREIGN KEY (id_estado_pedido) REFERENCES Estado_Pedido(id_estado_pedido)
);



-- Tabla Facturas
CREATE TABLE Facturas (
    id_factura INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    fecha_factura DATE NOT NULL,
    monto_total DECIMAL(10, 2),
    id_estatus_pago INT NOT NULL,
    FOREIGN KEY (id_pedido) REFERENCES Pedidos(id_pedido),
    FOREIGN KEY (id_estatus_pago) REFERENCES Estatus_Pago(id_estatus_pago)
);


-- Tabla Pagos
CREATE TABLE Pagos (
    id_pago INT AUTO_INCREMENT PRIMARY KEY,
    id_factura INT NOT NULL,
    fecha DATE NOT NULL,
    id_metodo_pago INT NOT NULL,
    monto_total DECIMAL(10, 2),
    FOREIGN KEY (id_factura) REFERENCES Facturas(id_factura),
    FOREIGN KEY (id_metodo_pago) REFERENCES Metodos_Pago(id_metodo_pago)
);

-- Tabla Productos_Proveedores (relación N:N)
CREATE TABLE Productos_Proveedores (
    id_producto INT NOT NULL,
    id_proveedor INT NOT NULL,
    PRIMARY KEY (id_producto, id_proveedor),
    FOREIGN KEY (id_producto) REFERENCES Productos(id_producto),
    FOREIGN KEY (id_proveedor) REFERENCES Proveedores(id_proveedor)
);

-- Insertar roles en la tabla Roles
INSERT INTO Roles (nombre) VALUES
('Administrador'),
('Vendedor'),
('Cliente'),
('Soporte'),
('Gerente'),
('Desarrollador'),
('Recursos Humanos'),
('Operaciones'),
('Marketing');


-- Insertar métodos de pago
INSERT INTO Metodos_Pago (metodo) VALUES
('Tarjeta de crédito'),
('PayPal'),
('Transferencia bancaria'),
('Efectivo'),
('Criptomonedas');
    

-- Insertar estatus de pago
INSERT INTO Estatus_Pago (estatus) VALUES
('Cancelada'),
('Pagada'),
('Pendiente');


-- Inserción de datos
INSERT INTO Clientes (nombre, email, telefono, direccion) VALUES
('Ana Pérez', 'ana.perez@gmail.com', '555-1234', 'Calle 1, Ciudad A'),
('Carlos López', 'carlos.lopez@gmail.com', '555-5678', 'Calle 2, Ciudad B'),
('Laura Gómez', 'laura.gomez@gmail.com', '555-1111', 'Calle 3, Ciudad C'),
('Pedro Martínez', 'pedro.martinez@gmail.com', '555-2222', 'Calle 4, Ciudad D'),
('Sofía Torres', 'sofia.torres@gmail.com', '555-3333', 'Calle 5, Ciudad E'),
('Luis Ramírez', 'luis.ramirez@gmail.com', '555-4444', 'Calle 6, Ciudad F'),
('Marta Jiménez', 'marta.jimenez@gmail.com', '555-5555', 'Calle 7, Ciudad G'),
('Javier Fernández', 'javier.fernandez@gmail.com', '555-6666', 'Calle 8, Ciudad H'),
('Patricia Morales', 'patricia.morales@gmail.com', '555-7777', 'Calle 9, Ciudad I'),
('Roberto García', 'roberto.garcia@gmail.com', '555-8888', 'Calle 10, Ciudad J'),
('María Rodríguez', 'maria.rodriguez@gmail.com', '555-9999', 'Calle 11, Ciudad K'),
('Fernando Torres', 'fernando.torres@gmail.com', '555-1010', 'Calle 12, Ciudad L'),
('Isabel Gómez', 'isabel.gomez@gmail.com', '555-1112', 'Calle 13, Ciudad M'),
('Ricardo Sánchez', 'ricardo.sanchez@gmail.com', '555-1213', 'Calle 14, Ciudad N'),
('Elena Ruiz', 'elena.ruiz@gmail.com', '555-1314', 'Calle 15, Ciudad O'),
('Alberto Mendoza', 'alberto.mendoza@gmail.com', '555-1415', 'Calle 16, Ciudad P'),
('Carolina Díaz', 'carolina.diaz@gmail.com', '555-1516', 'Calle 17, Ciudad Q'),
('Daniela Pérez', 'daniela.perez@gmail.com', '555-1617', 'Calle 18, Ciudad R'),
('Héctor López', 'hector.lopez@gmail.com', '555-1718', 'Calle 19, Ciudad S'),
('Sandra García', 'sandra.garcia@gmail.com', '555-1819', 'Calle 20, Ciudad T'),
('Andrés Ramírez', 'andres.ramirez@gmail.com', '555-1920', 'Calle 21, Ciudad U'),
('Beatriz Fernández', 'beatriz.fernandez@gmail.com', '555-2021', 'Calle 22, Ciudad V'),
('Eduardo Morales', 'eduardo.morales@gmail.com', '555-2122', 'Calle 23, Ciudad W'),
('Valeria Torres', 'valeria.torres@gmail.com', '555-2223', 'Calle 24, Ciudad X'),
('Cristina Gómez', 'cristina.gomez@gmail.com', '555-2324', 'Calle 25, Ciudad Y'),
('Miguel Rodríguez', 'miguel.rodriguez@gmail.com', '555-2425', 'Calle 26, Ciudad Z'),
('Lucía Sánchez', 'lucia.sanchez@gmail.com', '555-2526', 'Calle 27, Ciudad AA'),
('Pablo Ruiz', 'pablo.ruiz@gmail.com', '555-2627', 'Calle 28, Ciudad AB'),
('Natalia Mendoza', 'natalia.mendoza@gmail.com', '555-2728', 'Calle 29, Ciudad AC'),
('Víctor Díaz', 'victor.diaz@gmail.com', '555-2829', 'Calle 30, Ciudad AD'),
('Gabriela Pérez', 'gabriela.perez@gmail.com', '555-2930', 'Calle 31, Ciudad AE'),
('Francisco López', 'francisco.lopez@gmail.com', '555-3031', 'Calle 32, Ciudad AF'),
('Paula García', 'paula.garcia@gmail.com', '555-3132', 'Calle 33, Ciudad AG'),
('Jorge Ramírez', 'jorge.ramirez@gmail.com', '555-3233', 'Calle 34, Ciudad AH'),
('Claudia Fernández', 'claudia.fernandez@gmail.com', '555-3334', 'Calle 35, Ciudad AI'),
('Manuel Morales', 'manuel.morales@gmail.com', '555-3435', 'Calle 36, Ciudad AJ'),
('Teresa Torres', 'teresa.torres@gmail.com', '555-3536', 'Calle 37, Ciudad AK'),
('Rosa Gómez', 'rosa.gomez@gmail.com', '555-3637', 'Calle 38, Ciudad AL'),
('Enrique Rodríguez', 'enrique.rodriguez@gmail.com', '555-3738', 'Calle 39, Ciudad AM'),
('Alejandra Sánchez', 'alejandra.sanchez@gmail.com', '555-3839', 'Calle 40, Ciudad AN'),
('Diego Ruiz', 'diego.ruiz@gmail.com', '555-3930', 'Calle 41, Ciudad AO'),
('Mariana Mendoza', 'mariana.mendoza@gmail.com', '555-4031', 'Calle 42, Ciudad AP'),
('Sergio Díaz', 'sergio.diaz@gmail.com', '555-4132', 'Calle 43, Ciudad AQ'),
('Lorena Pérez', 'lorena.perez@gmail.com', '555-4233', 'Calle 44, Ciudad AR'),
('Antonio López', 'antonio.lopez@gmail.com', '555-4334', 'Calle 45, Ciudad AS'),
('Mónica García', 'monica.garcia@gmail.com', '555-4435', 'Calle 46, Ciudad AT'),
('Ángel Ramírez', 'angel.ramirez@gmail.com', '555-4536', 'Calle 47, Ciudad AU'),
('Camila Fernández', 'camila.fernandez@gmail.com', '555-4637', 'Calle 48, Ciudad AV'),
('Pedro Morales', 'pedro.morales@gmail.com', '555-4738', 'Calle 49, Ciudad AW');


INSERT INTO Estado_Pedido (estado) VALUES
('Pendiente'),
('Completado'),
('Cancelado');

INSERT INTO Marcas (nombre) VALUES
('Nike'),
('Adidas'),
('Puma'),
('Reebok'),
('Under Armour'),
('Samsung'),
('Apple'),
('Sony'),
('LG'),
('Microsoft'),
('Dell'),
('HP'),
('Lenovo'),
('Asus'),
('Acer'),
('Google'),
('Huawei'),
('Xiaomi'),
('Philips'),
('Panasonic');

INSERT INTO Productos (nombre, precio, stock, id_marca) VALUES
('Zapatillas Nike Air Max', 120.00, 50, 1),
('Camiseta Adidas Performance', 35.00, 100, 2),
('Sudadera Puma Essentials', 45.00, 80, 3),
('Short Reebok Training', 25.00, 60, 4),
('Leggings Under Armour HeatGear', 40.00, 70, 5),
('Smartphone Samsung Galaxy S23', 899.99, 30, 6),
('iPhone 14 Pro Max', 1199.99, 20, 7),
('Audífonos Sony WH-1000XM4', 299.99, 40, 8),
('Televisor LG OLED 55"', 999.99, 15, 9),
('Laptop Microsoft Surface Pro 9', 1099.99, 25, 10),
('Laptop Dell XPS 13', 999.99, 30, 11),
('Impresora HP LaserJet Pro', 199.99, 50, 12),
('Laptop Lenovo ThinkPad X1', 1299.99, 20, 13),
('Monitor Asus ROG Swift', 499.99, 10, 14),
('Laptop Acer Aspire 5', 499.99, 40, 15),
('Altavoz Google Nest Audio', 99.99, 80, 16),
('Smartwatch Huawei Watch GT 3', 249.99, 30, 17),
('Smartphone Xiaomi Redmi Note 12', 299.99, 50, 18),
('Cafetera Philips LatteGo', 399.99, 15, 19),
('Cámara Panasonic Lumix G100', 699.99, 10, 20),
('Zapatillas Nike Revolution 6', 75.00, 60, 1),
('Camiseta Adidas Originals', 30.00, 90, 2),
('Mochila Puma Phase', 25.00, 100, 3),
('Calcetines Reebok Sport', 10.00, 200, 4),
('Guantes Under Armour ColdGear', 35.00, 50, 5),
('Tablet Samsung Galaxy Tab S8', 699.99, 40, 6),
('iPad Pro 12.9"', 1299.99, 25, 7),
('Barra de sonido Sony HT-X8500', 399.99, 20, 8),
('Aspiradora LG CordZero', 499.99, 30, 9),
('Teclado Microsoft Ergonomic', 79.99, 100, 10),
('Monitor Dell UltraSharp 27"', 499.99, 25, 11),
('Ratón HP Wireless', 29.99, 150, 12),
('Laptop Lenovo IdeaPad 3', 549.99, 35, 13),
('Router Asus RT-AX86U', 299.99, 20, 14),
('Laptop Acer Nitro 5', 899.99, 30, 15),
('Chromecast Google TV', 49.99, 200, 16),
('Auriculares Huawei FreeBuds Pro', 179.99, 50, 17),
('Smartphone Xiaomi Mi 11 Lite', 349.99, 40, 18),
('Plancha Philips Azur', 79.99, 60, 19),
('Cámara Panasonic Lumix GH5', 1499.99, 10, 20),
('Zapatillas Nike Zoom Fly', 150.00, 40, 1),
('Camiseta Adidas Climacool', 25.00, 120, 2),
('Bolsa Puma Gym Sack', 20.00, 150, 3),
('Pantalones Reebok Joggers', 40.00, 70, 4),
('Chaqueta Under Armour Storm', 80.00, 30, 5),
('Smartwatch Samsung Galaxy Watch 5', 329.99, 35, 6),
('iPhone SE (2022)', 429.99, 50, 7),
('Audífonos Sony WF-1000XM4', 279.99, 60, 8),
('Refrigerador LG InstaView', 1999.99, 10, 9),
('Mouse Microsoft Arc', 59.99, 80, 10),
('Monitor Dell Gaming 32"', 699.99, 20, 11),
('Impresora HP DeskJet Plus', 99.99, 70, 12),
('Laptop Lenovo Legion 5', 1299.99, 15, 13),
('Router Asus ZenWiFi XT8', 399.99, 10, 14),
('Laptop Acer Swift 3', 699.99, 25, 15),
('Altavoz Google Mini', 49.99, 150, 16),
('Auriculares Huawei FreeBuds 4i', 99.99, 60, 17),
('Smartphone Xiaomi Poco X3 Pro', 249.99, 70, 18),
('Secadora Philips ThermoProtect', 49.99, 80, 19),
('Cámara Panasonic Lumix S5', 1799.99, 5, 20);

INSERT INTO Proveedores (nombre, email, telefono, direccion) VALUES
('Proveedor Global S.A.', 'contacto@global.com', '555-1234', 'Calle Principal 123, Ciudad A'),
('Distribuidora Universal', 'ventas@universal.com', '555-5678', 'Avenida Central 45, Ciudad B'),
('Comercializadora del Norte', 'info@norte.com', '555-1111', 'Calle Norte 67, Ciudad C'),
('Suministros del Sur', 'contacto@sursuministros.com', '555-2222', 'Avenida Sur 89, Ciudad D'),
('Importadora Omega', 'ventas@omegaimport.com', '555-3333', 'Calle Omega 101, Ciudad E'),
('Proveedora Alfa', 'info@alfaproveedor.com', '555-4444', 'Avenida Alfa 202, Ciudad F'),
('Servicios Logísticos Beta', 'logistica@beta.com', '555-5555', 'Calle Beta 303, Ciudad G'),
('Corporación Delta', 'contacto@delta.com', '555-6666', 'Avenida Delta 404, Ciudad H'),
('Proveedor Eficiente', 'ventas@eficiente.com', '555-7777', 'Calle Eficiencia 505, Ciudad I'),
('Suministros Industriales Zeta', 'info@zeta.com', '555-8888', 'Avenida Zeta 606, Ciudad J'),
('Comercializadora Sigma', 'contacto@sigma.com', '555-9999', 'Calle Sigma 707, Ciudad K'),
('Distribuidora Kappa', 'ventas@kappa.com', '555-1010', 'Avenida Kappa 808, Ciudad L'),
('Proveedora Lambda', 'info@lambda.com', '555-1112', 'Calle Lambda 909, Ciudad M'),
('Importadora Épsilon', 'contacto@epsilon.com', '555-1213', 'Avenida Épsilon 1010, Ciudad N'),
('Proveedor Gamma', 'ventas@gamma.com', '555-1314', 'Calle Gamma 1111, Ciudad O'),
('Servicios Logísticos Theta', 'logistica@theta.com', '555-1415', 'Avenida Theta 1212, Ciudad P'),
('Corporación Iota', 'contacto@iota.com', '555-1516', 'Calle Iota 1313, Ciudad Q'),
('Suministros Industriales Pi', 'info@pi.com', '555-1617', 'Avenida Pi 1414, Ciudad R'),
('Distribuidora Rho', 'ventas@rho.com', '555-1718', 'Calle Rho 1515, Ciudad S'),
('Proveedora Tau', 'info@tau.com', '555-1819', 'Avenida Tau 1616, Ciudad T'),
('Importadora Upsilon', 'contacto@upsilon.com', '555-1920', 'Calle Upsilon 1717, Ciudad U'),
('Proveedor Phi', 'ventas@phi.com', '555-2021', 'Avenida Phi 1818, Ciudad V'),
('Comercializadora Chi', 'info@chi.com', '555-2122', 'Calle Chi 1919, Ciudad W'),
('Suministros Industriales Psi', 'contacto@psi.com', '555-2223', 'Avenida Psi 2020, Ciudad X'),
('Distribuidora Omega Plus', 'ventas@omegaplus.com', '555-2324', 'Calle Omega Plus 2121, Ciudad Y'),
('Proveedora Nova', 'info@nova.com', '555-2425', 'Avenida Nova 2222, Ciudad Z'),
('Corporación Prime', 'contacto@prime.com', '555-2526', 'Calle Prime 2323, Ciudad AA'),
('Servicios Logísticos Max', 'logistica@max.com', '555-2627', 'Avenida Max 2424, Ciudad AB'),
('Distribuidora Elite', 'ventas@elite.com', '555-2728', 'Calle Elite 2525, Ciudad AC'),
('Proveedora Infinity', 'info@infinity.com', '555-2829', 'Avenida Infinity 2626, Ciudad AD');


INSERT INTO Productos_Proveedores (id_producto, id_proveedor) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(6, 6),
(7, 7),
(8, 8),
(9, 9),
(10, 10),
(11, 11),
(12, 12),
(13, 13),
(14, 14),
(15, 15),
(16, 16),
(17, 17),
(18, 18),
(19, 19),
(20, 20),
(1, 21),
(2, 22),
(3, 23),
(4, 24),
(5, 25),
(6, 26),
(7, 27),
(8, 28),
(9, 29),
(10, 30),
(11, 1),
(12, 2),
(13, 3),
(14, 4),
(15, 5),
(16, 6),
(17, 7),
(18, 8),
(19, 9),
(20, 10),
(1, 11),
(2, 12),
(3, 13),
(4, 14),
(5, 15),
(6, 16),
(7, 17),
(8, 18),
(9, 19),
(10, 20),
(11, 21),
(12, 22),
(13, 23),
(14, 24),
(15, 25),
(16, 26),
(17, 27),
(18, 28),
(19, 29),
(20, 30);


INSERT INTO Usuarios (nombre, email, contrasena, id_rol) VALUES
-- Administradores
('Carlos Pérez', 'carlos.perez@empresa.com', 'admin123', (SELECT id_rol FROM Roles WHERE nombre = 'Administrador')),
('María Gómez', 'maria.gomez@empresa.com', 'admin456', (SELECT id_rol FROM Roles WHERE nombre = 'Administrador')),
('Luis Fernández', 'luis.fernandez@empresa.com', 'admin789', (SELECT id_rol FROM Roles WHERE nombre = 'Administrador')),
('Ana Torres', 'ana.torres@empresa.com', 'admin321', (SELECT id_rol FROM Roles WHERE nombre = 'Administrador')),
('Jorge Ramírez', 'jorge.ramirez@empresa.com', 'admin654', (SELECT id_rol FROM Roles WHERE nombre = 'Administrador')),

-- Vendedores
('Sofía Martínez', 'sofia.martinez@empresa.com', 'vendedor123', (SELECT id_rol FROM Roles WHERE nombre = 'Vendedor')),
('Pedro López', 'pedro.lopez@empresa.com', 'vendedor456', (SELECT id_rol FROM Roles WHERE nombre = 'Vendedor')),
('Laura Sánchez', 'laura.sanchez@empresa.com', 'vendedor789', (SELECT id_rol FROM Roles WHERE nombre = 'Vendedor')),
('Diego Castro', 'diego.castro@empresa.com', 'vendedor321', (SELECT id_rol FROM Roles WHERE nombre = 'Vendedor')),
('Claudia Ruiz', 'claudia.ruiz@empresa.com', 'vendedor654', (SELECT id_rol FROM Roles WHERE nombre = 'Vendedor')),

-- Clientes
('Juan Hernández', 'juan.hernandez@correo.com', 'cliente123', (SELECT id_rol FROM Roles WHERE nombre = 'Cliente')),
('Elena Morales', 'elena.morales@correo.com', 'cliente456', (SELECT id_rol FROM Roles WHERE nombre = 'Cliente')),
('Andrés Vargas', 'andres.vargas@correo.com', 'cliente789', (SELECT id_rol FROM Roles WHERE nombre = 'Cliente')),
('Paola Ríos', 'paola.rios@correo.com', 'cliente321', (SELECT id_rol FROM Roles WHERE nombre = 'Cliente')),
('Héctor Ortiz', 'hector.ortiz@correo.com', 'cliente654', (SELECT id_rol FROM Roles WHERE nombre = 'Cliente')),

-- Soporte Técnico
('Mónica Flores', 'monica.flores@soporte.com', 'soporte123', (SELECT id_rol FROM Roles WHERE nombre = 'Soporte')),
('Gabriel Silva', 'gabriel.silva@soporte.com', 'soporte456', (SELECT id_rol FROM Roles WHERE nombre = 'Soporte')),
('Carolina Peña', 'carolina.pena@soporte.com', 'soporte789', (SELECT id_rol FROM Roles WHERE nombre = 'Soporte')),
('Fernando León', 'fernando.leon@soporte.com', 'soporte321', (SELECT id_rol FROM Roles WHERE nombre = 'Soporte')),
('Daniela Navarro', 'daniela.navarro@soporte.com', 'soporte654', (SELECT id_rol FROM Roles WHERE nombre = 'Soporte')),

-- Gerentes
('Roberto Vega', 'roberto.vega@empresa.com', 'gerente123', (SELECT id_rol FROM Roles WHERE nombre = 'Gerente')),
('Patricia Herrera', 'patricia.herrera@empresa.com', 'gerente456', (SELECT id_rol FROM Roles WHERE nombre = 'Gerente')),
('Oscar Méndez', 'oscar.mendez@empresa.com', 'gerente789', (SELECT id_rol FROM Roles WHERE nombre = 'Gerente')),
('Silvia Aguilar', 'silvia.aguilar@empresa.com', 'gerente321', (SELECT id_rol FROM Roles WHERE nombre = 'Gerente')),
('Ricardo Soto', 'ricardo.soto@empresa.com', 'gerente654', (SELECT id_rol FROM Roles WHERE nombre = 'Gerente')),

-- Desarrolladores
('Alejandro Ramírez', 'alejandro.ramirez@dev.com', 'dev123', (SELECT id_rol FROM Roles WHERE nombre = 'Desarrollador')),
('Natalia Campos', 'natalia.campos@dev.com', 'dev456', (SELECT id_rol FROM Roles WHERE nombre = 'Desarrollador')),
('David Reyes', 'david.reyes@dev.com', 'dev789', (SELECT id_rol FROM Roles WHERE nombre = 'Desarrollador')),
('Isabel Muñoz', 'isabel.munoz@dev.com', 'dev321', (SELECT id_rol FROM Roles WHERE nombre = 'Desarrollador')),
('Javier Paredes', 'javier.paredes@dev.com', 'dev654', (SELECT id_rol FROM Roles WHERE nombre = 'Desarrollador')),

-- Recursos Humanos
('Lucía Carrillo', 'lucia.carrillo@rh.com', 'rh123', (SELECT id_rol FROM Roles WHERE nombre = 'Recursos Humanos')),
('Esteban Morales', 'esteban.morales@rh.com', 'rh456', (SELECT id_rol FROM Roles WHERE nombre = 'Recursos Humanos')),
('Valeria Cruz', 'valeria.cruz@rh.com', 'rh789', (SELECT id_rol FROM Roles WHERE nombre = 'Recursos Humanos')),
('Francisco Márquez', 'francisco.marquez@rh.com', 'rh321', (SELECT id_rol FROM Roles WHERE nombre = 'Recursos Humanos')),
('Andrea Delgado', 'andrea.delgado@rh.com', 'rh654', (SELECT id_rol FROM Roles WHERE nombre = 'Recursos Humanos')),

-- Operaciones
('Sergio Bautista', 'sergio.bautista@ops.com', 'ops123', (SELECT id_rol FROM Roles WHERE nombre = 'Operaciones')),
('Diana López', 'diana.lopez@ops.com', 'ops456', (SELECT id_rol FROM Roles WHERE nombre = 'Operaciones')),
('Manuel Rivera', 'manuel.rivera@ops.com', 'ops789', (SELECT id_rol FROM Roles WHERE nombre = 'Operaciones')),
('Gloria Estrada', 'gloria.estrada@ops.com', 'ops321', (SELECT id_rol FROM Roles WHERE nombre = 'Operaciones')),
('Tomás Jiménez', 'tomas.jimenez@ops.com', 'ops654', (SELECT id_rol FROM Roles WHERE nombre = 'Operaciones')),

-- Marketing
('Camila Vargas', 'camila.vargas@marketing.com', 'mkt123', (SELECT id_rol FROM Roles WHERE nombre = 'Marketing')),
('Hugo Medina', 'hugo.medina@marketing.com', 'mkt456', (SELECT id_rol FROM Roles WHERE nombre = 'Marketing')),
('Adriana Salas', 'adriana.salas@marketing.com', 'mkt789', (SELECT id_rol FROM Roles WHERE nombre = 'Marketing')),
('Pablo Guzmán', 'pablo.guzman@marketing.com', 'mkt321', (SELECT id_rol FROM Roles WHERE nombre = 'Marketing')),
('Lorena Chávez', 'lorena.chavez@marketing.com', 'mkt654', (SELECT id_rol FROM Roles WHERE nombre = 'Marketing'));



INSERT INTO Pedidos (id_pedido, id_cliente, fecha_pedido, id_estado_pedido, monto_total) VALUES
(1, 1, '2023-01-01', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 150.00),
(2, 2, '2023-01-02', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 200.50),
(3, 3, '2023-01-03', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Cancelado'), 0.00),
(4, 4, '2023-01-04', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 75.25),
(5, 5, '2023-01-05', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 300.00),
(6, 6, '2023-01-06', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 45.99),
(7, 7, '2023-01-07', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 120.00),
(8, 8, '2023-01-08', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 500.00),
(9, 9, '2023-01-09', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 250.75),
(10, 10, '2023-01-10', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 180.00),
(11, 11, '2023-01-11', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Cancelado'), 0.00),
(12, 12, '2023-01-12', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 95.99),
(13, 13, '2023-01-13', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 220.00),
(14, 14, '2023-01-14', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 400.50),
(15, 15, '2023-01-15', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 75.00),
(16, 16, '2023-01-16', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 320.00),
(17, 17, '2023-01-17', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 60.99),
(18, 18, '2023-01-18', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 130.00),
(19, 19, '2023-01-19', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 560.00),
(20, 20, '2023-01-20', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 270.75),
(21, 21, '2023-01-21', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 190.00),
(22, 22, '2023-01-22', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Cancelado'), 0.00),
(23, 23, '2023-01-23', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 105.99),
(24, 24, '2023-01-24', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 240.00),
(25, 25, '2023-01-25', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 450.50),
(26, 26, '2023-01-26', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 85.00),
(27, 27, '2023-01-27', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 340.00),
(28, 28, '2023-01-28', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 70.99),
(29, 29, '2023-01-29', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 140.00),
(30, 30, '2023-01-30', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 580.00),
(31, 1, '2023-01-31', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 280.75),
(32, 2, '2023-02-01', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 200.00),
(33, 3, '2023-02-02', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Cancelado'), 0.00),
(34, 4, '2023-02-03', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 115.99),
(35, 5, '2023-02-04', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 260.00),
(36, 6, '2023-02-05', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 500.50),
(37, 7, '2023-02-06', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 95.00),
(38, 8, '2023-02-07', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 360.00),
(39, 9, '2023-02-08', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 80.99),
(40, 10, '2023-02-09', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 150.00),
(41, 11, '2023-02-10', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 600.00),
(42, 12, '2023-02-11', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 290.75),
(43, 13, '2023-02-12', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 210.00),
(44, 14, '2023-02-13', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Cancelado'), 0.00),
(45, 15, '2023-02-14', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 125.99),
(46, 16, '2023-02-15', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 280.00),
(47, 17, '2023-02-16', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 550.50),
(48, 18, '2023-02-17', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 105.00),
(49, 19, '2023-02-18', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 380.00),
(50, 20, '2023-02-19', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 90.99),
(51, 21, '2023-02-20', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 160.00),
(52, 22, '2023-02-21', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 620.00),
(53, 23, '2023-02-22', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 300.75),
(54, 24, '2023-02-23', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 220.00),
(55, 25, '2023-02-24', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Cancelado'), 0.00),
(56, 26, '2023-02-25', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 135.99),
(57, 27, '2023-02-26', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 300.00),
(58, 28, '2023-02-27', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 600.50),
(59, 29, '2023-02-28', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Pendiente'), 115.00),
(60, 30, '2023-03-01', (SELECT id_estado_pedido FROM Estado_Pedido WHERE estado = 'Completado'), 400.00);

INSERT INTO Facturas (id_factura, id_pedido, fecha_factura, monto_total, id_estatus_pago) VALUES
(1, 1, '2023-01-02', 150.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(2, 2, '2023-01-03', 200.50, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(3, 3, '2023-01-04', 0.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Cancelada')),
(4, 4, '2023-01-05', 75.25, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(5, 5, '2023-01-06', 300.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(6, 6, '2023-01-07', 45.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(7, 7, '2023-01-08', 120.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(8, 8, '2023-01-09', 500.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(9, 9, '2023-01-10', 250.75, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(10, 10, '2023-01-11', 180.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(11, 11, '2023-01-12', 0.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Cancelada')),
(12, 12, '2023-01-13', 95.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(13, 13, '2023-01-14', 220.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(14, 14, '2023-01-15', 400.50, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(15, 15, '2023-01-16', 75.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(16, 16, '2023-01-17', 320.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(17, 17, '2023-01-18', 60.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(18, 18, '2023-01-19', 130.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(19, 19, '2023-01-20', 560.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(20, 20, '2023-01-21', 270.75, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(21, 21, '2023-01-22', 190.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(22, 22, '2023-01-23', 0.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Cancelada')),
(23, 23, '2023-01-24', 105.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(24, 24, '2023-01-25', 240.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(25, 25, '2023-01-26', 450.50, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(26, 26, '2023-01-27', 85.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(27, 27, '2023-01-28', 340.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(28, 28, '2023-01-29', 70.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(29, 29, '2023-01-30', 140.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(30, 30, '2023-01-31', 580.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(31, 31, '2023-02-01', 280.75, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(32, 32, '2023-02-02', 200.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(33, 33, '2023-02-03', 0.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Cancelada')),
(34, 34, '2023-02-04', 115.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(35, 35, '2023-02-05', 260.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(36, 36, '2023-02-06', 500.50, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(37, 37, '2023-02-07', 95.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(38, 38, '2023-02-08', 360.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(39, 39, '2023-02-09', 80.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(40, 40, '2023-02-10', 150.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(41, 41, '2023-02-11', 600.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(42, 42, '2023-02-12', 290.75, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(43, 43, '2023-02-13', 210.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(44, 44, '2023-02-14', 0.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Cancelada')),
(45, 45, '2023-02-15', 125.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(46, 46, '2023-02-16', 280.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(47, 47, '2023-02-17', 550.50, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(48, 48, '2023-02-18', 105.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente')),
(49, 49, '2023-02-19', 380.00, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pagada')),
(50, 50, '2023-02-20', 90.99, (SELECT id_estatus_pago FROM Estatus_Pago WHERE estatus = 'Pendiente'));

INSERT INTO Pagos (id_pago, id_factura, fecha, monto_total, id_metodo_pago) VALUES
-- Facturas pagadas
(1, 2, '2023-01-03', 200.50, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Tarjeta de crédito')),
(2, 5, '2023-01-06', 300.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'PayPal')),
(3, 8, '2023-01-09', 500.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Transferencia bancaria')),
(4, 9, '2023-01-10', 250.75, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Efectivo')),
(5, 10, '2023-01-11', 180.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Criptomonedas')),
(6, 14, '2023-01-15', 400.50, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Tarjeta de crédito')),
(7, 16, '2023-01-17', 320.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'PayPal')),
(8, 19, '2023-01-20', 560.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Transferencia bancaria')),
(9, 20, '2023-01-21', 270.75, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Efectivo')),
(10, 21, '2023-01-22', 190.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Criptomonedas')),
(11, 25, '2023-01-26', 450.50, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Tarjeta de crédito')),
(12, 27, '2023-01-28', 340.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'PayPal')),
(13, 30, '2023-01-31', 580.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Transferencia bancaria')),
(14, 31, '2023-02-01', 280.75, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Efectivo')),
(15, 32, '2023-02-02', 200.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Criptomonedas')),
(16, 36, '2023-02-06', 500.50, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Tarjeta de crédito')),
(17, 38, '2023-02-08', 360.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'PayPal')),
(18, 41, '2023-02-10', 600.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Transferencia bancaria')),
(19, 42, '2023-02-11', 290.75, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Efectivo')),
(20, 43, '2023-02-12', 210.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Criptomonedas')),
(21, 47, '2023-02-17', 550.50, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'Tarjeta de crédito')),
(22, 49, '2023-02-19', 380.00, (SELECT id_metodo_pago FROM Metodos_Pago WHERE metodo = 'PayPal'));