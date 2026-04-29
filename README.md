# Taller Docker de Cero a Experto 🐳

## Ejercicio Completo: Construir y Desplegar una Aplicación E-Commerce de 3 Capas

### Arquitectura

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Frontend   │────▶│   Backend   │────▶│ Base de Datos│
│   (Nginx)    │     │ (FastAPI +  │     │  (MySQL 8)   │
│   Puerto 80  │     │  Uvicorn)   │     │  Puerto 3306 │
│              │     │  Puerto 5000│     │              │
└─────────────┘     └─────────────┘     └─────────────┘
```

### La Aplicación

Un sistema e-commerce completo con:
- Catálogo de productos con marcas y proveedores
- Gestión de clientes
- Seguimiento de pedidos con flujo de estados
- Facturación y procesamiento de pagos
- Dashboard con estadísticas en tiempo real (procedimientos almacenados)
- Carrito de compras con checkout completo

### Esquema de Base de Datos

```
Clientes ──< Pedidos ──< Facturas ──< Pagos
                │                        │
          Estado_Pedido            Metodos_Pago
                                         │
Marcas ──< Productos >── Proveedores  Estatus_Pago
                    (N:N)
Roles ──< Usuarios
```

### Lo que Aprenderás

| Módulo | Tema |
|--------|------|
| 1 | Conceptos básicos de Docker: imágenes, contenedores, Dockerfile |
| 2 | Construir un contenedor para el backend Python |
| 3 | Aplicaciones multi-contenedor con Docker Compose |
| 4 | Redes entre contenedores |
| 5 | Volúmenes y persistencia de datos |
| 6 | Variables de entorno y configuración |
| 7 | Construcciones multi-etapa y optimización |
| 8 | Despliegue en AWS (ECS con Fargate) |
| 9 | Seguridad en Docker |
| 10 | Infraestructura como Código con CloudFormation + CI/CD |

---

## Prerrequisitos

- Docker Desktop o Colima instalado
- AWS CLI configurado (para el Módulo 8)
- Un editor de texto
- Conocimientos básicos de Python

---

## Estructura del Proyecto

```
docker-workshop/
├── frontend/
│   ├── Dockerfile
│   ├── nginx.conf
│   └── static/
│       └── index.html
├── backend/
│   ├── Dockerfile
│   ├── Dockerfile.prod
│   ├── requirements.txt
│   ├── main.py
│   └── app/
│       ├── __init__.py
│       ├── models.py
│       ├── routes.py
│       ├── schemas.py
│       ├── database.py
│       └── config.py
├── database/
│   ├── ecommerce_practica.sql
│   ├── dashboard_procedures.sql
│   ├── programacion.sql
│   └── init/
│       └── 01-run-all.sh
├── docker-compose.yml
├── docker-compose.prod.yml
├── .env.example
├── aws/
│   └── deploy.sh
└── exercises/
    ├── module1-basics.md
    ├── module2-backend.md
    └── ...
```

---

## Inicio Rápido

```bash
# 1. Entrar al proyecto
cd docker-workshop

# 2. Copiar archivo de entorno
cp .env.example .env

# 3. Construir y ejecutar todo
docker compose up --build

# 4. Abrir http://localhost en tu navegador
```

La base de datos se inicializa automáticamente con el esquema completo de e-commerce
y datos de prueba (productos, clientes, pedidos, facturas, pagos) en la primera ejecución.

### Verificar que funciona

```bash
# Verificar el estado del backend
curl http://localhost/api/health

# Ver la documentación interactiva de la API (Swagger)
# Abrir http://localhost:5000/docs

# Ver las estadísticas del dashboard
curl http://localhost/api/dashboard
```

---

## Guía Módulo por Módulo

Trabaja cada módulo en la carpeta `exercises/` de forma secuencial.
Cada módulo se construye sobre el anterior e incluye tareas prácticas.
