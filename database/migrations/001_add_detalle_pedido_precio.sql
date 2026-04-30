-- Migración 001: Agregar columna precio_unitario a Detalle_Pedido
-- Permite registrar el precio al momento de la compra (puede cambiar después)

ALTER TABLE Detalle_Pedido
ADD COLUMN precio_unitario DECIMAL(10,2) DEFAULT NULL AFTER cantidad;
