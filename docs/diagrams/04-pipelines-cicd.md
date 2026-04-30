# Pipelines CI/CD

## Pipeline Unificado (Módulo 10)

```mermaid
graph LR
    GH["📂 GitHub<br/>Push a main"] --> CB["🔨 CodeBuild<br/>Build Docker<br/>Push ECR<br/>Upload S3"]
    CB --> CFN["☁️ CloudFormation<br/>Deploy Stack"]
    CFN --> NET["🔲 Networking"]
    CFN --> DB["🗄️ Database"]
    CFN --> ECS["📦 Containers"]
    
    style GH fill:#333,color:#fff
    style CB fill:#ff9900,color:#fff
    style CFN fill:#1f77b4,color:#fff
```

## Pipelines Separados por Servicio (Módulo 11)

```mermaid
graph TB
    GH["📂 GitHub Push"] --> P1 & P2 & P3 & P4

    subgraph P1["Pipeline 1: Infraestructura"]
        I1["Upload Templates<br/>a S3"] --> I2["CloudFormation<br/>Networking"]
    end

    subgraph P2["Pipeline 2: Base de Datos"]
        D1["CloudFormation<br/>RDS MySQL"] --> D2["CodeBuild<br/>Migraciones SQL"]
    end

    subgraph P3["Pipeline 3: Backend"]
        B1["CodeBuild<br/>Docker Build"] --> B2["Push ECR"] --> B3["🐤 CodeDeploy<br/>Canary 10%→100%"]
    end

    subgraph P4["Pipeline 4: Frontend"]
        F1["CodeBuild<br/>Docker Build"] --> F2["Push ECR +<br/>Sync S3"]
        F2 --> F3["CloudFront<br/>Invalidación"]
        F2 --> F4["ECS Update"]
    end

    style P1 fill:#e8e8e8
    style P2 fill:#e8f4fd
    style P3 fill:#fff3e0
    style P4 fill:#e8f5e9
```

## Canary Deployment (Backend)

```mermaid
sequenceDiagram
    participant U as 👤 Usuarios
    participant ALB as ⚖️ ALB
    participant Blue as 🔵 Blue (v1)
    participant Green as 🟢 Green (v2)
    participant CD as 🚀 CodeDeploy

    Note over CD: Inicio del despliegue
    CD->>Green: Despliega nueva versión (v2)
    
    Note over ALB: Minuto 0: 100% → Blue
    U->>ALB: Peticiones
    ALB->>Blue: 100% tráfico
    
    Note over ALB: Minuto 1: 90% Blue, 10% Green
    CD->>ALB: Cambiar a Canary 10%
    U->>ALB: Peticiones
    ALB->>Blue: 90% tráfico
    ALB->>Green: 10% tráfico
    
    Note over CD: Minuto 1-10: Monitoreo
    CD->>CD: Verificar health checks
    
    alt Sin errores
        Note over ALB: Minuto 10: 0% Blue, 100% Green
        CD->>ALB: Migrar 100% a Green
        U->>ALB: Peticiones
        ALB->>Green: 100% tráfico
        CD->>Blue: Terminar instancias Blue
    else Errores detectados
        Note over ALB: Auto-rollback
        CD->>ALB: Revertir a Blue 100%
        U->>ALB: Peticiones
        ALB->>Blue: 100% tráfico
        CD->>Green: Terminar instancias Green
    end
```
