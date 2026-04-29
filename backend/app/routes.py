"""Rutas de la API REST del e-commerce.
Incluye endpoints para productos, clientes, pedidos, facturas, pagos y dashboard.
"""

from datetime import date
from typing import Optional

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func, text
from sqlalchemy.orm import Session, joinedload

from app.database import get_db
from app.models import (
    Cliente,
    EstadoPedido,
    EstatusPago,
    Factura,
    Marca,
    MetodoPago,
    Pago,
    Pedido,
    Producto,
    Proveedor,
)
from app.schemas import (
    ClienteDetail,
    ClienteOut,
    CompraCreate,
    CompraOut,
    DashboardOut,
    FacturaOut,
    MarcaOut,
    MetodoPagoOut,
    PagoCreate,
    PagoOut,
    PedidoCreate,
    PedidoOut,
    PedidoUpdate,
    ProductoCreate,
    ProductoOut,
    ProveedorOut,
)

router = APIRouter(prefix="/api")


# --- Verificación de salud ---
@router.get("/health")
def health():
    """Endpoint para verificar que el backend está funcionando."""
    return {"status": "healthy", "database": "mysql", "framework": "fastapi"}


# =============================================
# PRODUCTOS
# =============================================

@router.get("/productos", response_model=list[ProductoOut])
def get_productos(marca: Optional[int] = None, db: Session = Depends(get_db)):
    """Obtener todos los productos. Filtrar opcionalmente por marca."""
    query = db.query(Producto).options(joinedload(Producto.marca))
    if marca:
        query = query.filter(Producto.id_marca == marca)
    productos = query.order_by(Producto.nombre).all()
    return [
        ProductoOut(
            id_producto=p.id_producto, nombre=p.nombre, precio=p.precio,
            stock=p.stock, id_marca=p.id_marca,
            marca=p.marca.nombre if p.marca else None,
        )
        for p in productos
    ]


@router.get("/productos/{pid}", response_model=ProductoOut)
def get_producto(pid: int, db: Session = Depends(get_db)):
    """Obtener un producto por su ID."""
    p = db.query(Producto).options(joinedload(Producto.marca)).get(pid)
    if not p:
        raise HTTPException(status_code=404, detail="Producto no encontrado")
    return ProductoOut(
        id_producto=p.id_producto, nombre=p.nombre, precio=p.precio,
        stock=p.stock, id_marca=p.id_marca,
        marca=p.marca.nombre if p.marca else None,
    )


@router.post("/productos", response_model=ProductoOut, status_code=201)
def create_producto(data: ProductoCreate, db: Session = Depends(get_db)):
    """Crear un nuevo producto."""
    producto = Producto(
        nombre=data.nombre, precio=data.precio,
        stock=data.stock, id_marca=data.id_marca,
    )
    db.add(producto)
    db.commit()
    db.refresh(producto)
    if producto.id_marca:
        db.refresh(producto, ["marca"])
    return ProductoOut(
        id_producto=producto.id_producto, nombre=producto.nombre,
        precio=producto.precio, stock=producto.stock,
        id_marca=producto.id_marca,
        marca=producto.marca.nombre if producto.marca else None,
    )


# =============================================
# COMPRAR (pedido + factura + actualización de stock)
# =============================================

@router.post("/comprar", response_model=CompraOut, status_code=201)
def comprar(data: CompraCreate, db: Session = Depends(get_db)):
    """Realizar una compra completa: crea pedido, factura y descuenta stock."""
    # Validar cliente
    cliente = db.query(Cliente).get(data.id_cliente)
    if not cliente:
        raise HTTPException(status_code=404, detail="Cliente no encontrado")

    # Validar productos y calcular total
    items_detail = []
    monto_total = 0.0
    for item in data.items:
        producto = db.query(Producto).get(item.id_producto)
        if not producto:
            raise HTTPException(
                status_code=404, detail=f"Producto {item.id_producto} no encontrado"
            )
        if producto.stock < item.cantidad:
            raise HTTPException(
                status_code=400,
                detail=f"Stock insuficiente para '{producto.nombre}'. Disponible: {producto.stock}",
            )
        subtotal = float(producto.precio) * item.cantidad
        items_detail.append({
            "id_producto": producto.id_producto,
            "nombre": producto.nombre,
            "cantidad": item.cantidad,
            "precio_unitario": float(producto.precio),
            "subtotal": subtotal,
        })
        monto_total += subtotal

    # Crear pedido con estado "Pendiente"
    estado_pendiente = db.query(EstadoPedido).filter_by(estado="Pendiente").first()
    pedido = Pedido(
        id_cliente=data.id_cliente,
        fecha_pedido=date.today(),
        id_estado_pedido=estado_pendiente.id_estado_pedido,
        monto_total=monto_total,
    )
    db.add(pedido)
    db.flush()  # Obtener el ID del pedido sin hacer commit

    # Crear factura con estatus "Pendiente"
    estatus_pendiente = db.query(EstatusPago).filter_by(estatus="Pendiente").first()
    factura = Factura(
        id_pedido=pedido.id_pedido,
        fecha_factura=date.today(),
        monto_total=monto_total,
        id_estatus_pago=estatus_pendiente.id_estatus_pago,
    )
    db.add(factura)

    # Descontar stock de cada producto
    for item in data.items:
        producto = db.query(Producto).get(item.id_producto)
        producto.stock -= item.cantidad

    db.commit()
    db.refresh(pedido)
    db.refresh(factura)

    return CompraOut(
        id_pedido=pedido.id_pedido,
        id_factura=factura.id_factura,
        cliente=cliente.nombre,
        items=items_detail,
        monto_total=monto_total,
        estado="Pendiente",
        estatus_pago="Pendiente",
    )


# =============================================
# PAGOS
# =============================================

@router.get("/pagos", response_model=list[PagoOut])
def get_pagos(db: Session = Depends(get_db)):
    """Obtener todos los pagos registrados."""
    pagos = (
        db.query(Pago).options(joinedload(Pago.metodo))
        .order_by(Pago.fecha.desc()).all()
    )
    return [
        PagoOut(
            id_pago=p.id_pago, id_factura=p.id_factura, fecha=p.fecha,
            metodo=p.metodo.metodo if p.metodo else None,
            monto_total=p.monto_total or 0,
        )
        for p in pagos
    ]


@router.post("/pagos", response_model=PagoOut, status_code=201)
def create_pago(data: PagoCreate, db: Session = Depends(get_db)):
    """Registrar un pago para una factura pendiente.
    Actualiza el estatus de la factura a 'Pagada' y el pedido a 'Completado'."""
    # Validar factura
    factura = db.query(Factura).options(joinedload(Factura.estatus)).get(data.id_factura)
    if not factura:
        raise HTTPException(status_code=404, detail="Factura no encontrada")
    if factura.estatus and factura.estatus.estatus == "Pagada":
        raise HTTPException(status_code=400, detail="Esta factura ya fue pagada")
    if factura.estatus and factura.estatus.estatus == "Cancelada":
        raise HTTPException(status_code=400, detail="Esta factura está cancelada")

    # Validar método de pago
    metodo = db.query(MetodoPago).get(data.id_metodo_pago)
    if not metodo:
        raise HTTPException(status_code=404, detail="Método de pago no encontrado")

    # Crear el registro de pago
    pago = Pago(
        id_factura=data.id_factura, fecha=date.today(),
        id_metodo_pago=data.id_metodo_pago, monto_total=data.monto_total,
    )
    db.add(pago)

    # Actualizar estatus de factura a "Pagada"
    estatus_pagada = db.query(EstatusPago).filter_by(estatus="Pagada").first()
    factura.id_estatus_pago = estatus_pagada.id_estatus_pago

    # Actualizar estado del pedido a "Completado"
    pedido = db.query(Pedido).get(factura.id_pedido)
    if pedido:
        estado_completado = db.query(EstadoPedido).filter_by(estado="Completado").first()
        if estado_completado:
            pedido.id_estado_pedido = estado_completado.id_estado_pedido

    db.commit()
    db.refresh(pago)

    return PagoOut(
        id_pago=pago.id_pago, id_factura=pago.id_factura, fecha=pago.fecha,
        metodo=metodo.metodo,
        monto_total=float(pago.monto_total) if pago.monto_total else 0,
    )


# =============================================
# FACTURAS
# =============================================

@router.get("/facturas/pendientes", response_model=list[FacturaOut])
def get_facturas_pendientes(db: Session = Depends(get_db)):
    """Obtener solo las facturas con estatus 'Pendiente' (para el formulario de pago)."""
    facturas = (
        db.query(Factura).join(EstatusPago)
        .filter(EstatusPago.estatus == "Pendiente")
        .options(joinedload(Factura.estatus))
        .order_by(Factura.fecha_factura.desc()).all()
    )
    return [
        FacturaOut(
            id_factura=f.id_factura, id_pedido=f.id_pedido,
            fecha_factura=f.fecha_factura, monto_total=f.monto_total or 0,
            estatus=f.estatus.estatus if f.estatus else None,
        )
        for f in facturas
    ]


@router.get("/facturas", response_model=list[FacturaOut])
def get_facturas(db: Session = Depends(get_db)):
    """Obtener todas las facturas."""
    facturas = (
        db.query(Factura).options(joinedload(Factura.estatus))
        .order_by(Factura.fecha_factura.desc()).all()
    )
    return [
        FacturaOut(
            id_factura=f.id_factura, id_pedido=f.id_pedido,
            fecha_factura=f.fecha_factura, monto_total=f.monto_total or 0,
            estatus=f.estatus.estatus if f.estatus else None,
        )
        for f in facturas
    ]


# =============================================
# MARCAS
# =============================================

@router.get("/marcas", response_model=list[MarcaOut])
def get_marcas(db: Session = Depends(get_db)):
    """Obtener todas las marcas ordenadas por nombre."""
    return db.query(Marca).order_by(Marca.nombre).all()


# =============================================
# CLIENTES
# =============================================

@router.get("/clientes", response_model=list[ClienteOut])
def get_clientes(db: Session = Depends(get_db)):
    """Obtener todos los clientes ordenados por nombre."""
    return db.query(Cliente).order_by(Cliente.nombre).all()


@router.get("/clientes/{cid}", response_model=ClienteDetail)
def get_cliente(cid: int, db: Session = Depends(get_db)):
    """Obtener un cliente con sus pedidos."""
    c = (
        db.query(Cliente)
        .options(joinedload(Cliente.pedidos).joinedload(Pedido.estado))
        .filter(Cliente.id_cliente == cid).first()
    )
    if not c:
        raise HTTPException(status_code=404, detail="Cliente no encontrado")
    return ClienteDetail(
        id_cliente=c.id_cliente, nombre=c.nombre, email=c.email,
        telefono=c.telefono, direccion=c.direccion,
        pedidos=[
            PedidoOut(
                id_pedido=p.id_pedido, id_cliente=p.id_cliente, cliente=c.nombre,
                fecha_pedido=p.fecha_pedido,
                estado=p.estado.estado if p.estado else None,
                monto_total=p.monto_total or 0,
            )
            for p in c.pedidos
        ],
    )


# =============================================
# PEDIDOS
# =============================================

@router.get("/pedidos", response_model=list[PedidoOut])
def get_pedidos(estado: Optional[str] = None, db: Session = Depends(get_db)):
    """Obtener todos los pedidos. Filtrar opcionalmente por estado."""
    query = db.query(Pedido).options(
        joinedload(Pedido.cliente), joinedload(Pedido.estado)
    )
    if estado:
        query = query.join(EstadoPedido).filter(EstadoPedido.estado == estado)
    pedidos = query.order_by(Pedido.fecha_pedido.desc()).all()
    return [
        PedidoOut(
            id_pedido=p.id_pedido, id_cliente=p.id_cliente,
            cliente=p.cliente.nombre if p.cliente else None,
            fecha_pedido=p.fecha_pedido,
            estado=p.estado.estado if p.estado else None,
            monto_total=p.monto_total or 0,
        )
        for p in pedidos
    ]


@router.post("/pedidos", response_model=PedidoOut, status_code=201)
def create_pedido(data: PedidoCreate, db: Session = Depends(get_db)):
    """Crear un nuevo pedido con estado 'Pendiente'."""
    estado = db.query(EstadoPedido).filter_by(estado="Pendiente").first()
    if not estado:
        raise HTTPException(status_code=500, detail="Estado 'Pendiente' no encontrado")
    pedido = Pedido(
        id_cliente=data.id_cliente, fecha_pedido=date.today(),
        id_estado_pedido=estado.id_estado_pedido, monto_total=data.monto_total,
    )
    db.add(pedido)
    db.commit()
    db.refresh(pedido)
    return PedidoOut(
        id_pedido=pedido.id_pedido, id_cliente=pedido.id_cliente,
        cliente=None, fecha_pedido=pedido.fecha_pedido,
        estado="Pendiente", monto_total=pedido.monto_total or 0,
    )


@router.put("/pedidos/{pid}", response_model=PedidoOut)
def update_pedido(pid: int, data: PedidoUpdate, db: Session = Depends(get_db)):
    """Actualizar el estado o monto de un pedido existente."""
    pedido = (
        db.query(Pedido)
        .options(joinedload(Pedido.cliente), joinedload(Pedido.estado))
        .get(pid)
    )
    if not pedido:
        raise HTTPException(status_code=404, detail="Pedido no encontrado")
    if data.estado:
        estado = db.query(EstadoPedido).filter_by(estado=data.estado).first()
        if estado:
            pedido.id_estado_pedido = estado.id_estado_pedido
    if data.monto_total is not None:
        pedido.monto_total = data.monto_total
    db.commit()
    db.refresh(pedido)
    return PedidoOut(
        id_pedido=pedido.id_pedido, id_cliente=pedido.id_cliente,
        cliente=pedido.cliente.nombre if pedido.cliente else None,
        fecha_pedido=pedido.fecha_pedido,
        estado=pedido.estado.estado if pedido.estado else None,
        monto_total=pedido.monto_total or 0,
    )


# =============================================
# PROVEEDORES
# =============================================

@router.get("/proveedores", response_model=list[ProveedorOut])
def get_proveedores(db: Session = Depends(get_db)):
    """Obtener todos los proveedores ordenados por nombre."""
    return db.query(Proveedor).order_by(Proveedor.nombre).all()


# =============================================
# MÉTODOS DE PAGO
# =============================================

@router.get("/metodos-pago", response_model=list[MetodoPagoOut])
def get_metodos_pago(db: Session = Depends(get_db)):
    """Obtener todos los métodos de pago disponibles."""
    return db.query(MetodoPago).all()


# =============================================
# DASHBOARD (usa procedimientos almacenados)
# =============================================

@router.get("/dashboard", response_model=DashboardOut)
def dashboard(db: Session = Depends(get_db)):
    """Obtener estadísticas del dashboard usando procedimientos almacenados de MySQL.

    Llama a 4 procedimientos:
    - ObtenerEstadisticasDashboard: totales generales
    - ObtenerTopClientes: top 5 clientes por gasto
    - ObtenerVentasPorMetodoPago: ventas agrupadas por método de pago
    - ObtenerPedidosPorEstado: pedidos agrupados por estado
    """
    conn = db.connection()

    # Llamar ObtenerEstadisticasDashboard (5 parámetros OUT)
    conn.execute(
        text("CALL ObtenerEstadisticasDashboard(@total_productos, @total_clientes, @total_pedidos, @pedidos_pendientes, @ingresos_totales)")
    )
    row = conn.execute(
        text("SELECT @total_productos, @total_clientes, @total_pedidos, @pedidos_pendientes, @ingresos_totales")
    ).fetchone()
    total_productos = int(row[0] or 0)
    total_clientes = int(row[1] or 0)
    total_pedidos = int(row[2] or 0)
    pedidos_pendientes = int(row[3] or 0)
    ingresos_totales = float(row[4] or 0)

    # Llamar ObtenerTopClientes(5) — top 5 clientes
    result = conn.execute(text("CALL ObtenerTopClientes(5)"))
    top_clientes = [
        {"nombre": r[1], "email": r[2], "total_pedidos": int(r[3]), "total_gastado": float(r[4])}
        for r in result.fetchall()
    ]
    result.close()

    # Llamar ObtenerVentasPorMetodoPago — ventas por método
    result = conn.execute(text("CALL ObtenerVentasPorMetodoPago()"))
    ventas_por_metodo = [
        {"metodo": r[0], "total_pagos": int(r[1]), "monto_total": float(r[2])}
        for r in result.fetchall()
    ]
    result.close()

    # Llamar ObtenerPedidosPorEstado — pedidos por estado
    result = conn.execute(text("CALL ObtenerPedidosPorEstado()"))
    pedidos_por_estado = [
        {"estado": r[0], "total": int(r[1])}
        for r in result.fetchall()
    ]
    result.close()

    return DashboardOut(
        total_productos=total_productos,
        total_clientes=total_clientes,
        total_pedidos=total_pedidos,
        pedidos_pendientes=pedidos_pendientes,
        ingresos_totales=ingresos_totales,
        top_clientes=top_clientes,
        ventas_por_metodo=ventas_por_metodo,
        pedidos_por_estado=pedidos_por_estado,
    )
