from sqlalchemy import Column, Date, ForeignKey, Integer, Numeric, String, Table, Text
from sqlalchemy.orm import relationship

from app.database import Base

productos_proveedores = Table(
    "Productos_Proveedores",
    Base.metadata,
    Column("id_producto", Integer, ForeignKey("Productos.id_producto"), primary_key=True),
    Column("id_proveedor", Integer, ForeignKey("Proveedores.id_proveedor"), primary_key=True),
)


class Cliente(Base):
    __tablename__ = "Clientes"

    id_cliente = Column(Integer, primary_key=True, autoincrement=True)
    nombre = Column(String(50), nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    telefono = Column(String(15))
    direccion = Column(Text)

    pedidos = relationship("Pedido", back_populates="cliente")


class Marca(Base):
    __tablename__ = "Marcas"

    id_marca = Column(Integer, primary_key=True, autoincrement=True)
    nombre = Column(String(50), unique=True, nullable=False)

    productos = relationship("Producto", back_populates="marca")


class Proveedor(Base):
    __tablename__ = "Proveedores"

    id_proveedor = Column(Integer, primary_key=True, autoincrement=True)
    nombre = Column(String(50), nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    telefono = Column(String(15))
    direccion = Column(Text)


class Producto(Base):
    __tablename__ = "Productos"

    id_producto = Column(Integer, primary_key=True, autoincrement=True)
    nombre = Column(String(100), nullable=False)
    precio = Column(Numeric(10, 2), nullable=False)
    stock = Column(Integer, nullable=False)
    id_marca = Column(Integer, ForeignKey("Marcas.id_marca"))

    marca = relationship("Marca", back_populates="productos")
    proveedores = relationship("Proveedor", secondary=productos_proveedores, backref="productos")


class MetodoPago(Base):
    __tablename__ = "Metodos_Pago"

    id_metodo_pago = Column(Integer, primary_key=True, autoincrement=True)
    metodo = Column(String(50), unique=True, nullable=False)


class Rol(Base):
    __tablename__ = "Roles"

    id_rol = Column(Integer, primary_key=True, autoincrement=True)
    nombre = Column(String(50), unique=True, nullable=False)


class Usuario(Base):
    __tablename__ = "Usuarios"

    id_usuario = Column(Integer, primary_key=True, autoincrement=True)
    nombre = Column(String(50), nullable=False)
    contrasena = Column(String(60), nullable=False)
    email = Column(String(100), unique=True, nullable=False)
    id_rol = Column(Integer, ForeignKey("Roles.id_rol"), nullable=False)

    rol = relationship("Rol", backref="usuarios")


class EstadoPedido(Base):
    __tablename__ = "Estado_Pedido"

    id_estado_pedido = Column(Integer, primary_key=True, autoincrement=True)
    estado = Column(String(50), nullable=False)


class EstatusPago(Base):
    __tablename__ = "Estatus_Pago"

    id_estatus_pago = Column(Integer, primary_key=True, autoincrement=True)
    estatus = Column(String(50), unique=True, nullable=False)


class Pedido(Base):
    __tablename__ = "Pedidos"

    id_pedido = Column(Integer, primary_key=True, autoincrement=True)
    id_cliente = Column(Integer, ForeignKey("Clientes.id_cliente"), nullable=False)
    fecha_pedido = Column(Date, nullable=False)
    id_estado_pedido = Column(Integer, ForeignKey("Estado_Pedido.id_estado_pedido"), nullable=False)
    monto_total = Column(Numeric(10, 2))

    cliente = relationship("Cliente", back_populates="pedidos")
    estado = relationship("EstadoPedido", backref="pedidos")
    facturas = relationship("Factura", back_populates="pedido")


class Factura(Base):
    __tablename__ = "Facturas"

    id_factura = Column(Integer, primary_key=True, autoincrement=True)
    id_pedido = Column(Integer, ForeignKey("Pedidos.id_pedido"), nullable=False)
    fecha_factura = Column(Date, nullable=False)
    monto_total = Column(Numeric(10, 2))
    id_estatus_pago = Column(Integer, ForeignKey("Estatus_Pago.id_estatus_pago"), nullable=False)

    pedido = relationship("Pedido", back_populates="facturas")
    estatus = relationship("EstatusPago", backref="facturas")
    pagos = relationship("Pago", back_populates="factura")


class Pago(Base):
    __tablename__ = "Pagos"

    id_pago = Column(Integer, primary_key=True, autoincrement=True)
    id_factura = Column(Integer, ForeignKey("Facturas.id_factura"), nullable=False)
    fecha = Column(Date, nullable=False)
    id_metodo_pago = Column(Integer, ForeignKey("Metodos_Pago.id_metodo_pago"), nullable=False)
    monto_total = Column(Numeric(10, 2))

    factura = relationship("Factura", back_populates="pagos")
    metodo = relationship("MetodoPago", backref="pagos")
