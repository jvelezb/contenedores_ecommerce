"""Esquemas Pydantic para validación de datos de entrada y salida de la API."""

from datetime import date
from typing import Optional

from pydantic import BaseModel


# --- Clientes ---
class ClienteOut(BaseModel):
    id_cliente: int
    nombre: str
    email: str
    telefono: Optional[str] = None
    direccion: Optional[str] = None

    model_config = {"from_attributes": True}


class ClienteDetail(ClienteOut):
    """Cliente con su lista de pedidos."""
    pedidos: list["PedidoOut"] = []


# --- Marcas ---
class MarcaOut(BaseModel):
    id_marca: int
    nombre: str

    model_config = {"from_attributes": True}


# --- Proveedores ---
class ProveedorOut(BaseModel):
    id_proveedor: int
    nombre: str
    email: str
    telefono: Optional[str] = None
    direccion: Optional[str] = None

    model_config = {"from_attributes": True}


# --- Productos ---
class ProductoOut(BaseModel):
    id_producto: int
    nombre: str
    precio: float
    stock: int
    id_marca: Optional[int] = None
    marca: Optional[str] = None

    model_config = {"from_attributes": True}


class ProductoCreate(BaseModel):
    """Datos requeridos para crear un nuevo producto."""
    nombre: str
    precio: float
    stock: int
    id_marca: Optional[int] = None


# --- Métodos de Pago ---
class MetodoPagoOut(BaseModel):
    id_metodo_pago: int
    metodo: str

    model_config = {"from_attributes": True}


# --- Pedidos ---
class PedidoOut(BaseModel):
    id_pedido: int
    id_cliente: int
    cliente: Optional[str] = None
    fecha_pedido: date
    estado: Optional[str] = None
    monto_total: float = 0.0

    model_config = {"from_attributes": True}


class PedidoCreate(BaseModel):
    """Datos requeridos para crear un pedido."""
    id_cliente: int
    monto_total: float = 0.0


class PedidoUpdate(BaseModel):
    """Campos opcionales para actualizar un pedido."""
    estado: Optional[str] = None
    monto_total: Optional[float] = None


# --- Compra (comprar = pedido + factura en un solo paso) ---
class CompraItem(BaseModel):
    """Un producto y su cantidad dentro de una compra."""
    id_producto: int
    cantidad: int


class CompraCreate(BaseModel):
    """Datos para realizar una compra completa."""
    id_cliente: int
    items: list[CompraItem]


class CompraOut(BaseModel):
    """Resultado de una compra exitosa."""
    id_pedido: int
    id_factura: int
    cliente: str
    items: list[dict]
    monto_total: float
    estado: str
    estatus_pago: str


# --- Facturas ---
class FacturaOut(BaseModel):
    id_factura: int
    id_pedido: int
    fecha_factura: date
    monto_total: float = 0.0
    estatus: Optional[str] = None

    model_config = {"from_attributes": True}


# --- Pagos ---
class PagoOut(BaseModel):
    id_pago: int
    id_factura: int
    fecha: date
    metodo: Optional[str] = None
    monto_total: float = 0.0

    model_config = {"from_attributes": True}


class PagoCreate(BaseModel):
    """Datos requeridos para registrar un pago."""
    id_factura: int
    id_metodo_pago: int
    monto_total: float


# --- Dashboard ---
class DashboardOut(BaseModel):
    """Estadísticas generales obtenidas mediante procedimientos almacenados."""
    total_productos: int
    total_clientes: int
    total_pedidos: int
    pedidos_pendientes: int
    ingresos_totales: float
    top_clientes: list[dict] = []
    ventas_por_metodo: list[dict] = []
    pedidos_por_estado: list[dict] = []
