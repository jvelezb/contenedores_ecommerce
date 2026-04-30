# Taller Docker de Cero a Experto 🐳

## Ejercicio Completo: Construir y Desplegar una Aplicación E-Commerce de 3 Capas

---

## 📐 Diagramas de Arquitectura

Todos los diagramas usan [Mermaid](https://mermaid.js.org/) y se renderizan automáticamente en GitHub.

| Diagrama | Descripción | Archivo |
|----------|-------------|---------|
| 🏠 [Arquitectura Local](docs/diagrams/01-arquitectura-local.md) | Docker Compose: Nginx + FastAPI + MySQL | `docs/diagrams/01-arquitectura-local.md` |
| ☁️ [Arquitectura AWS](docs/diagrams/02-arquitectura-aws.md) | ECS Fargate + ALB + RDS en 2 AZs | `docs/diagrams/02-arquitectura-aws.md` |
| 🔲 [Networking VPC](docs/diagrams/03-networking-vpc.md) | VPC /16, 6 subnets, Security Groups | `docs/diagrams/03-networking-vpc.md` |
| 🚀 [Pipelines CI/CD](docs/diagrams/04-pipelines-cicd.md) | 4 pipelines + Canary Deployment | `docs/diagrams/04-pipelines-cicd.md` |
| 📊 [Observabilidad](docs/diagrams/05-observabilidad.md) | CloudWatch: Logs, Métricas, Alarmas, Dashboard | `docs/diagrams/05-observabilidad.md` |
| 🗄️ [Base de Datos](docs/diagrams/06-base-de-datos.md) | Diagrama ER completo del e-commerce | `docs/diagrams/06-base-de-datos.md` |

---

## Arquitectura Local (Docker Compose)

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Frontend   │────▶│   Backend   │────▶│ Base de Datos│
│   (Nginx)    │     │ (FastAPI +  │     │  (MySQL 8)   │
│   Puerto 80  │     │  Uvicorn)   │     │  Puerto 3306 │
│              │     │  Puerto 5000│     │              │
└─────────────┘     └─────────────┘     └─────────────┘
```

## Arquitectura AWS

```
┌─────────────────────────────────────────────────────────┐
│                    VPC 10.0.0.0/16                       │
│                                                          │
│  AZ-1                          AZ-2                      │
│  ┌───────────────────┐        ┌───────────────────┐     │
│  │ Frontend 10.0.1/24│        │ Frontend 10.0.4/24│     │
│  │   [ALB + Nginx]   │        │   [ALB + Nginx]   │     │
│  ├───────────────────┤        ├───────────────────┤     │
│  │ Backend  10.0.2/24│        │ Backend  10.0.5/24│     │
│  │  [ECS Fargate]    │        │  [ECS Fargate]    │     │
│  ├───────────────────┤        ├───────────────────┤     │
│  │ Database 10.0.3/24│        │ Database 10.0.6/24│     │
│  │   [RDS MySQL]     │        │   [RDS MySQL]     │     │
│  └───────────────────┘        └───────────────────┘     │
└─────────────────────────────────────────────────────────┘
```

---

## La Aplicación

Un sistema e-commerce completo con:
- Catálogo de productos con marcas y proveedores
- Gestión de clientes
- Carrito de compras con checkout completo
- Seguimiento de pedidos con flujo de estados
- Facturación y procesamiento de pagos
- Dashboard con estadísticas en tiempo real (procedimientos almacenados)

> Ver el [diagrama ER completo](docs/diagrams/06-base-de-datos.md) de la base de datos.

---

## Lo que Aprenderás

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
| 11 | Pipelines CI/CD Avanzados — Canary Deploy, Migraciones BD, S3/CloudFront |
| 12 | Monitoreo y Observabilidad con CloudWatch |

---

## Prerrequisitos

- Docker Desktop o Colima instalado
- AWS CLI configurado (para Módulos 8-12)
- Un editor de texto
- Conocimientos básicos de Python

---

## Estructura del Proyecto

```
docker-workshop/
├── frontend/                    # Capa 1: Nginx + Bootstrap
│   ├── Dockerfile
│   ├── nginx.conf
│   └── static/index.html
├── backend/                     # Capa 2: FastAPI + Uvicorn
│   ├── Dockerfile / Dockerfile.prod
│   ├── main.py
│   └── app/ (config, database, models, routes, schemas)
├── database/                    # Capa 3: MySQL
│   ├── ecommerce_practica.sql
│   ├── dashboard_procedures.sql
│   ├── programacion.sql
│   ├── migrations/              # Migraciones incrementales
│   └── init/01-run-all.sh
├── cloudformation/              # Infraestructura como Código
│   ├── main.yaml               # Stack principal (nested)
│   ├── networking.yaml          # VPC, Subnets, SGs
│   ├── database.yaml            # RDS MySQL
│   ├── containers.yaml          # ECS Fargate + ALB + Auto Scaling
│   ├── observability.yaml       # CloudWatch Logs, Alarmas, Dashboard
│   └── pipelines/               # CI/CD por servicio
│       ├── infra-pipeline.yaml
│       ├── database-pipeline.yaml
│       ├── backend-pipeline.yaml
│       └── frontend-pipeline.yaml
├── docs/diagrams/               # Diagramas de arquitectura (Mermaid)
├── exercises/                   # 12 módulos de ejercicios
├── docker-compose.yml           # Desarrollo local
├── docker-compose.prod.yml      # Producción local
├── buildspec.yml                # AWS CodeBuild
└── .env.example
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

> 💡 Los [diagramas de arquitectura](docs/diagrams/) te ayudarán a visualizar
> lo que estás construyendo en cada módulo.
