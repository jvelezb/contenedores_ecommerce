# Networking — VPC y Subnets

```mermaid
graph TB
    subgraph VPC["🔲 VPC 10.0.0.0/16"]
        direction TB
        
        subgraph AZ1["Zona de Disponibilidad 1"]
            FE1["🟢 Frontend Subnet<br/>10.0.1.0/24<br/>PÚBLICA<br/>ALB + Nginx"]
            BE1["🟠 Backend Subnet<br/>10.0.2.0/24<br/>PRIVADA<br/>ECS Fargate"]
            DB1["🔵 Database Subnet<br/>10.0.3.0/24<br/>PRIVADA<br/>RDS MySQL"]
        end
        
        subgraph AZ2["Zona de Disponibilidad 2"]
            FE2["🟢 Frontend Subnet<br/>10.0.4.0/24<br/>PÚBLICA<br/>ALB + Nginx"]
            BE2["🟠 Backend Subnet<br/>10.0.5.0/24<br/>PRIVADA<br/>ECS Fargate"]
            DB2["🔵 Database Subnet<br/>10.0.6.0/24<br/>PRIVADA<br/>RDS MySQL"]
        end
        
        IGW["🌐 Internet Gateway"]
        NAT["🔒 NAT Gateway<br/>(en subnet pública)"]
        
        RT_PUB["📋 Route Table Pública<br/>0.0.0.0/0 → IGW"]
        RT_PRIV["📋 Route Table Privada<br/>0.0.0.0/0 → NAT"]
    end
    
    INTERNET["🌍 Internet"] --> IGW
    IGW --> FE1
    IGW --> FE2
    FE1 --> RT_PUB
    FE2 --> RT_PUB
    BE1 --> RT_PRIV
    BE2 --> RT_PRIV
    DB1 --> RT_PRIV
    DB2 --> RT_PRIV
    RT_PRIV --> NAT
    NAT --> IGW

    style FE1 fill:#2ca02c,color:#fff
    style FE2 fill:#2ca02c,color:#fff
    style BE1 fill:#ff9900,color:#fff
    style BE2 fill:#ff9900,color:#fff
    style DB1 fill:#1f77b4,color:#fff
    style DB2 fill:#1f77b4,color:#fff
```

## Security Groups (Cadena de Confianza)

```mermaid
graph LR
    INTERNET["🌍 Internet"] -->|"80, 443"| SG_FE["🛡️ Frontend SG<br/>Acepta: 80, 443<br/>desde 0.0.0.0/0"]
    SG_FE -->|"5000"| SG_BE["🛡️ Backend SG<br/>Acepta: 5000<br/>desde Frontend SG"]
    SG_BE -->|"3306"| SG_DB["🛡️ Database SG<br/>Acepta: 3306<br/>desde Backend SG"]
    
    style SG_FE fill:#2ca02c,color:#fff
    style SG_BE fill:#ff9900,color:#fff
    style SG_DB fill:#1f77b4,color:#fff
```
