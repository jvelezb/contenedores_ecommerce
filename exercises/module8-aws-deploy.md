# Módulo 8: Despliegue en AWS

## Objetivo
Desplegar la aplicación de 3 capas en AWS usando Amazon ECS con Fargate.

---

## Arquitectura en AWS

```
                    ┌──────────────────────────────────────────┐
                    │              Nube de AWS                   │
                    │                                            │
Internet ──▶ [ ALB ] ──▶ ┌─────────────────────────────┐       │
                    │     │   Clúster ECS (Fargate)      │       │
                    │     │                               │       │
                    │     │  ┌──────────┐  ┌──────────┐  │       │
                    │     │  │ Frontend │  │ Backend  │  │       │
                    │     │  │  (Nginx) │  │(FastAPI) │  │       │
                    │     │  └──────────┘  └────┬─────┘  │       │
                    │     │                      │        │       │
                    │     └──────────────────────┼────────┘       │
                    │                            │                │
                    │                     [ Amazon RDS ]          │
                    │                      (MySQL 8)              │
                    └──────────────────────────────────────────┘
```

## Prerrequisitos

- AWS CLI instalado y configurado
- Una cuenta de AWS con permisos para ECR, ECS, RDS, VPC, ALB
- Docker ejecutándose localmente

---

## Ejercicios

### 8.1 — Crear un Repositorio ECR

Amazon ECR (Elastic Container Registry) almacena tus imágenes Docker.

```bash
# Establecer tu región
export AWS_REGION=us-east-1

# Crear repositorios para frontend y backend
aws ecr create-repository --repository-name workshop/frontend --region $AWS_REGION
aws ecr create-repository --repository-name workshop/backend --region $AWS_REGION

# Obtener la URI del registro
export ECR_URI=$(aws sts get-caller-identity --query Account --output text).dkr.ecr.$AWS_REGION.amazonaws.com
echo "ECR URI: $ECR_URI"
```

### 8.2 — Construir y Subir Imágenes

```bash
# Autenticar Docker con ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $ECR_URI

# Construir imágenes de producción
docker build -t $ECR_URI/workshop/backend:latest -f backend/Dockerfile.prod backend/
docker build -t $ECR_URI/workshop/frontend:latest frontend/

# Subir a ECR
docker push $ECR_URI/workshop/backend:latest
docker push $ECR_URI/workshop/frontend:latest
```

### 8.3 — Crear la Base de Datos (RDS)

```bash
# Crear un grupo de seguridad para RDS
aws ec2 create-security-group \
  --group-name workshop-db-sg \
  --description "Grupo de seguridad para la base de datos del taller"

# Crear la instancia RDS MySQL
aws rds create-db-instance \
  --db-instance-identifier workshop-db \
  --db-instance-class db.t3.micro \
  --engine mysql \
  --engine-version 8.0 \
  --master-username ecomuser \
  --master-user-password ecompass123 \
  --allocated-storage 20 \
  --db-name ecommerce_practica \
  --no-publicly-accessible
```

**Nota**: En producción, usa AWS Secrets Manager para las credenciales.
Después de que RDS esté listo, carga el esquema:
```bash
mysql -h <RDS_ENDPOINT> -u ecomuser -pecompass123 ecommerce_practica < database/ecommerce_practica.sql
```

### 8.4 — Crear el Clúster ECS

```bash
# Crear un clúster ECS con Fargate
aws ecs create-cluster --cluster-name workshop-cluster

# Verificar
aws ecs describe-clusters --clusters workshop-cluster
```

### 8.5 — Crear Definiciones de Tareas

Crea el archivo `aws/backend-task-def.json`:

```json
{
  "family": "workshop-backend",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "256",
  "memory": "512",
  "containerDefinitions": [
    {
      "name": "backend",
      "image": "<ECR_URI>/workshop/backend:latest",
      "portMappings": [
        {
          "containerPort": 5000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {
          "name": "DATABASE_URL",
          "value": "mysql+pymysql://ecomuser:ecompass123@<RDS_ENDPOINT>:3306/ecommerce_practica"
        }
      ],
      "logConfiguration": {
        "logDriver": "awslogs",
        "options": {
          "awslogs-group": "/ecs/workshop-backend",
          "awslogs-region": "us-east-1",
          "awslogs-stream-prefix": "ecs"
        }
      }
    }
  ]
}
```

```bash
# Registrar la definición de tarea
aws ecs register-task-definition --cli-input-json file://aws/backend-task-def.json
```

### 8.6 — Crear un Balanceador de Carga (ALB)

```bash
# Crear ALB
aws elbv2 create-load-balancer \
  --name workshop-alb \
  --subnets <subnet-1> <subnet-2> \
  --security-groups <sg-id>

# Crear grupos de destino para frontend y backend
aws elbv2 create-target-group \
  --name workshop-backend-tg \
  --protocol HTTP \
  --port 5000 \
  --vpc-id <vpc-id> \
  --target-type ip \
  --health-check-path /api/health
```

### 8.7 — Crear Servicios ECS

```bash
# Crear el servicio del backend
aws ecs create-service \
  --cluster workshop-cluster \
  --service-name backend-service \
  --task-definition workshop-backend \
  --desired-count 2 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[<subnet-1>,<subnet-2>],securityGroups=[<sg-id>]}" \
  --load-balancers "targetGroupArn=<tg-arn>,containerName=backend,containerPort=5000"
```

### 8.8 — Verificar el Despliegue

```bash
# Obtener el nombre DNS del ALB
aws elbv2 describe-load-balancers --names workshop-alb \
  --query 'LoadBalancers[0].DNSName' --output text

# Probar el endpoint de salud
curl http://<ALB_DNS>/api/health

# Verificar el estado del servicio
aws ecs describe-services \
  --cluster workshop-cluster \
  --services backend-service \
  --query 'services[0].{status:status,running:runningCount,desired:desiredCount}'
```

### 8.9 — Limpiar Recursos de AWS

```bash
# Eliminar servicios ECS
aws ecs update-service --cluster workshop-cluster --service backend-service --desired-count 0
aws ecs delete-service --cluster workshop-cluster --service backend-service

# Eliminar clúster
aws ecs delete-cluster --cluster workshop-cluster

# Eliminar RDS
aws rds delete-db-instance --db-instance-identifier workshop-db --skip-final-snapshot

# Eliminar repositorios ECR
aws ecr delete-repository --repository-name workshop/frontend --force
aws ecr delete-repository --repository-name workshop/backend --force

# Eliminar ALB y grupos de destino
aws elbv2 delete-load-balancer --load-balancer-arn <alb-arn>
aws elbv2 delete-target-group --target-group-arn <tg-arn>
```

---

## Servicios de AWS Utilizados

| Servicio | Propósito |
|----------|-----------|
| ECR | Registro de imágenes Docker |
| ECS + Fargate | Orquestación de contenedores serverless |
| RDS | Base de datos MySQL administrada |
| ALB | Balanceo de carga y enrutamiento |
| CloudWatch | Logs y monitoreo |
| VPC | Aislamiento de red |

---

## Verificación
Deberías poder:
- [ ] Subir imágenes Docker a Amazon ECR
- [ ] Crear un clúster ECS con Fargate
- [ ] Desplegar contenedores como servicios ECS
- [ ] Conectar a una base de datos RDS administrada
- [ ] Configurar un Balanceador de Carga (ALB)
- [ ] Limpiar todos los recursos de AWS
