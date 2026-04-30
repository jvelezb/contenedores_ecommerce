# Arquitectura AWS (ECS Fargate + RDS)

```mermaid
graph TB
    INTERNET["🌍 Internet"] -->|HTTP/HTTPS| ALB

    subgraph VPC["VPC 10.0.0.0/16"]
        subgraph AZ1["AZ-1"]
            subgraph PUB1["Frontend Subnet<br/>10.0.1.0/24 (pública)"]
                ALB["⚖️ Application<br/>Load Balancer"]
            end
            subgraph PRIV1["Backend Subnet<br/>10.0.2.0/24 (privada)"]
                ECS1["📦 ECS Fargate<br/>Backend Task 1"]
                ECS_FE1["📦 ECS Fargate<br/>Frontend Task 1"]
            end
            subgraph DB1["Database Subnet<br/>10.0.3.0/24 (privada)"]
                RDS1["🗄️ RDS MySQL<br/>(primary)"]
            end
        end

        subgraph AZ2["AZ-2"]
            subgraph PUB2["Frontend Subnet<br/>10.0.4.0/24 (pública)"]
                ALB2["⚖️ ALB<br/>(multi-AZ)"]
            end
            subgraph PRIV2["Backend Subnet<br/>10.0.5.0/24 (privada)"]
                ECS2["📦 ECS Fargate<br/>Backend Task 2"]
                ECS_FE2["📦 ECS Fargate<br/>Frontend Task 2"]
            end
            subgraph DB2["Database Subnet<br/>10.0.6.0/24 (privada)"]
                RDS2["🗄️ RDS MySQL<br/>(standby)"]
            end
        end

        NAT["🔒 NAT Gateway"]
        IGW["🌐 Internet Gateway"]
    end

    ALB -->|"/api/*"| ECS1
    ALB -->|"/api/*"| ECS2
    ALB -->|"/"| ECS_FE1
    ALB -->|"/"| ECS_FE2
    ECS1 -->|"3306"| RDS1
    ECS2 -->|"3306"| RDS1
    IGW --> ALB
    ECS1 --> NAT
    ECS2 --> NAT
    NAT --> IGW

    style ALB fill:#ff9900,color:#fff
    style ECS1 fill:#ff9900,color:#fff
    style ECS2 fill:#ff9900,color:#fff
    style ECS_FE1 fill:#2ca02c,color:#fff
    style ECS_FE2 fill:#2ca02c,color:#fff
    style RDS1 fill:#1f77b4,color:#fff
    style RDS2 fill:#1f77b4,color:#fff
    style NAT fill:#666,color:#fff
    style IGW fill:#666,color:#fff
```
