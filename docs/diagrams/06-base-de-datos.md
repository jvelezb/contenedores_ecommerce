# Esquema de Base de Datos

```mermaid
erDiagram
    Clientes ||--o{ Pedidos : "tiene"
    Pedidos ||--o{ Facturas : "genera"
    Facturas ||--o{ Pagos : "recibe"
    Pedidos }o--|| Estado_Pedido : "tiene estado"
    Facturas }o--|| Estatus_Pago : "tiene estatus"
    Pagos }o--|| Metodos_Pago : "usa método"
    Productos }o--|| Marcas : "pertenece a"
    Productos }o--o{ Proveedores : "suministrado por"
    Usuarios }o--|| Roles : "tiene rol"
    Pedidos ||--o{ Detalle_Pedido : "contiene"
    Detalle_Pedido }o--|| Productos : "incluye"

    Clientes {
        int id_cliente PK
        varchar nombre
        varchar email UK
        varchar telefono
        text direccion
    }

    Productos {
        int id_producto PK
        varchar nombre
        decimal precio
        int stock
        int id_marca FK
    }

    Marcas {
        int id_marca PK
        varchar nombre UK
    }

    Pedidos {
        int id_pedido PK
        int id_cliente FK
        date fecha_pedido
        int id_estado_pedido FK
        decimal monto_total
    }

    Facturas {
        int id_factura PK
        int id_pedido FK
        date fecha_factura
        decimal monto_total
        int id_estatus_pago FK
    }

    Pagos {
        int id_pago PK
        int id_factura FK
        date fecha
        int id_metodo_pago FK
        decimal monto_total
    }

    Estado_Pedido {
        int id_estado_pedido PK
        varchar estado
    }

    Estatus_Pago {
        int id_estatus_pago PK
        varchar estatus
    }

    Metodos_Pago {
        int id_metodo_pago PK
        varchar metodo
    }

    Proveedores {
        int id_proveedor PK
        varchar nombre
        varchar email UK
        varchar telefono
        text direccion
    }

    Usuarios {
        int id_usuario PK
        varchar nombre
        char contrasena
        varchar email UK
        int id_rol FK
    }

    Roles {
        int id_rol PK
        varchar nombre UK
    }

    Detalle_Pedido {
        int id_detalle_pedido PK
        int id_pedido FK
        int id_producto FK
        int cantidad
    }
```
