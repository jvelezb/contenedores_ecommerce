# Observabilidad y Monitoreo

```mermaid
graph TB
    subgraph APP["Aplicación en Producción"]
        ECS["📦 ECS Fargate<br/>Backend + Frontend"]
        ALB["⚖️ ALB"]
        RDS["🗄️ RDS MySQL"]
    end

    subgraph CW["☁️ CloudWatch"]
        subgraph LOGS["📋 Logs"]
            LG1["/ecs/ecommerce/backend"]
            LG2["/ecs/ecommerce/frontend"]
        end
        
        subgraph MF["🔍 Metric Filters"]
            MF1["Http5xxCount"]
            MF2["PythonExceptionCount"]
            MF3["DatabaseErrorCount"]
        end
        
        subgraph METRICS["📊 Métricas"]
            M1["ECS: CPU, Memoria, Tasks"]
            M2["ALB: Latencia, 5xx, Requests"]
            M3["RDS: CPU, Conexiones, Disco"]
            M4["Custom: Excepciones, DB Errors"]
        end
        
        subgraph ALARMS["🚨 Alarmas (11)"]
            A1["CPU > 80%"]
            A2["Memoria > 85%"]
            A3["5xx > 10"]
            A4["Latencia > 2s"]
            A5["Disco < 2GB"]
            A6["...más"]
        end
        
        DASH["📊 Dashboard<br/>12 widgets"]
    end

    SNS["📧 SNS<br/>Email Alerts"]

    ECS -->|"stdout/stderr"| LG1
    ECS -->|"stdout/stderr"| LG2
    LG1 --> MF1 & MF2 & MF3
    MF1 & MF2 & MF3 --> M4
    ECS --> M1
    ALB --> M2
    RDS --> M3
    M1 & M2 & M3 & M4 --> ALARMS
    ALARMS -->|"Estado: ALARM"| SNS
    M1 & M2 & M3 & M4 --> DASH

    style ECS fill:#ff9900,color:#fff
    style ALB fill:#ff9900,color:#fff
    style RDS fill:#1f77b4,color:#fff
    style SNS fill:#d62728,color:#fff
    style DASH fill:#2ca02c,color:#fff
```

## Flujo de una Alerta

```mermaid
sequenceDiagram
    participant APP as 📦 Backend
    participant CW as ☁️ CloudWatch
    participant SNS as 📧 SNS
    participant OPS as 👤 Operador

    APP->>CW: Log: "HTTP/1.0 500 Internal Server Error"
    CW->>CW: Metric Filter: Http5xxCount +1
    Note over CW: Evalúa cada 5 min:<br/>Sum(Http5xxCount) > 10?
    CW->>CW: ALARM: ecommerce-alb-5xx-high
    CW->>SNS: Publicar alerta
    SNS->>OPS: 📧 Email: "Más de 10 errores 5xx"
    OPS->>CW: Abrir Dashboard
    OPS->>CW: CloudWatch Insights:<br/>filter @message like /500/
    OPS->>APP: Investigar y corregir
    APP->>CW: Errores resueltos
    CW->>CW: OK: ecommerce-alb-5xx-high
    CW->>SNS: Publicar resolución
    SNS->>OPS: 📧 Email: "Alarma resuelta"
```
