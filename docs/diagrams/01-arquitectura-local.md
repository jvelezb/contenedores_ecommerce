# Arquitectura Local (Docker Compose)

```mermaid
graph TB
    subgraph "Docker Compose — Desarrollo Local"
        subgraph "Capa 1: Frontend"
            NGINX["🌐 Nginx<br/>Puerto 80"]
        end
        
        subgraph "Capa 2: Backend"
            FASTAPI["⚡ FastAPI + Uvicorn<br/>Puerto 5000<br/>--reload"]
        end
        
        subgraph "Capa 3: Base de Datos"
            MYSQL["🗄️ MySQL 8.0<br/>Puerto 3306<br/>utf8mb4"]
        end
    end
    
    USUARIO["👤 Usuario<br/>http://localhost"] -->|Puerto 80| NGINX
    NGINX -->|"/api/* → proxy_pass"| FASTAPI
    NGINX -->|"/ → static files"| NGINX
    FASTAPI -->|"PyMySQL<br/>Puerto 3306"| MYSQL
    
    VOLUMEN_CODE["📁 ./backend:/app<br/>(bind mount)"] -.->|"Hot reload"| FASTAPI
    VOLUMEN_DB["💾 mysqldata<br/>(named volume)"] -.->|"Persistencia"| MYSQL
    INIT_SQL["📄 ecommerce_practica.sql<br/>programacion.sql<br/>dashboard_procedures.sql"] -.->|"Carga inicial"| MYSQL

    style NGINX fill:#2ca02c,color:#fff
    style FASTAPI fill:#ff9900,color:#fff
    style MYSQL fill:#1f77b4,color:#fff
    style USUARIO fill:#333,color:#fff
```
