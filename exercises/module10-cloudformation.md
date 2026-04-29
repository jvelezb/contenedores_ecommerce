# Módulo 10: Infraestructura como Código con CloudFormation

## Objetivo
Crear y desplegar la infraestructura completa de la aplicación e-commerce en AWS usando CloudFormation con templates anidados (nested stacks) y un pipeline CI/CD.

---

## Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                        VPC 10.0.0.0/16                       │
│                                                               │
│  AZ-1 (us-east-1a)              AZ-2 (us-east-1b)           │
│  ┌─────────────────┐            ┌─────────────────┐          │
│  │ Frontend (pub)  │            │ Frontend (pub)  │          │
│  │ 10.0.1.0/24     │            │ 10.0.4.0/24     │          │
│  │   [ALB + Nginx] │            │   [ALB + Nginx] │          │
│  ├─────────────────┤            ├─────────────────┤          │
│  │ Backend (priv)  │            │ Backend (priv)  │          │
│  │ 10.0.2.0/24     │            │ 10.0.5.0/24     │          │
│  │  [ECS Fargate]  │            │  [ECS Fargate]  │          │
│  ├─────────────────┤            ├─────────────────┤          │
│  │ Database (priv) │            │ Database (priv) │          │
│  │ 10.0.3.0/24     │            │ 10.0.6.0/24     │          │
│  │   [RDS MySQL]   │            │   [RDS MySQL]   │          │
│  └─────────────────┘            └─────────────────┘          │
└─────────────────────────────────────────────────────────────┘

Pipeline CI/CD:
GitHub → CodeBuild → ECR + S3 → CloudFormation → ECS + RDS
```

---

## Conceptos

- **CloudFormation**: Servicio de AWS para definir infraestructura como código (IaC) en YAML/JSON
- **Nested Stacks**: Dividir templates grandes en sub-templates reutilizables
- **Parameters/Outputs**: Pasar valores entre stacks anidados
- **CodePipeline**: Servicio de CI/CD que orquesta el flujo de despliegue
- **CodeBuild**: Servicio que construye imágenes Docker y ejecuta scripts

---

## Estructura de Templates

```
cloudformation/
├── main.yaml           ← Stack principal (orquesta los nested stacks)
├── networking.yaml     ← VPC, Subnets, IGW, NAT, Route Tables, Security Groups
├── database.yaml       ← RDS MySQL Free Tier
├── containers.yaml     ← ECS Cluster, Task Definitions, Services, ALB, Auto Scaling
└── pipeline.yaml       ← CodePipeline + CodeBuild + ECR (se despliega por separado)
```

---

## Ejercicios

### 10.1 — Entender la Estructura de Networking

Abre `cloudformation/networking.yaml` y responde:

1. ¿Qué CIDR tiene la VPC?
2. ¿Cuántas subnets se crean y en cuántas AZs?
3. ¿Cuáles subnets son públicas y cuáles privadas?
4. ¿Para qué sirve el NAT Gateway?
5. ¿Cómo se aísla el tráfico entre capas usando Security Groups?

**Diagrama de subnets**:

| Subnet | CIDR | AZ | Tipo | Propósito |
|--------|------|----|------|-----------|
| Frontend AZ1 | 10.0.1.0/24 | AZ-1 | Pública | ALB + Nginx |
| Backend AZ1 | 10.0.2.0/24 | AZ-1 | Privada | ECS Fargate |
| Database AZ1 | 10.0.3.0/24 | AZ-1 | Privada | RDS MySQL |
| Frontend AZ2 | 10.0.4.0/24 | AZ-2 | Pública | ALB + Nginx |
| Backend AZ2 | 10.0.5.0/24 | AZ-2 | Privada | ECS Fargate |
| Database AZ2 | 10.0.6.0/24 | AZ-2 | Privada | RDS MySQL |

### 10.2 — Entender la Base de Datos

Abre `cloudformation/database.yaml` y responde:

1. ¿Qué tipo de instancia usa RDS? ¿Es Free Tier?
2. ¿Por qué se necesita un DB Subnet Group?
3. ¿Quién puede conectarse a la base de datos? (revisa el Security Group)
4. ¿Qué pasa si se elimina el stack? (revisa DeletionPolicy)

### 10.3 — Entender los Contenedores

Abre `cloudformation/containers.yaml` y responde:

1. ¿Cuántos servicios ECS se crean?
2. ¿Cómo sabe el ALB enviar `/api/*` al backend y `/` al frontend?
3. ¿Qué métricas usa el Auto Scaling para escalar?
4. ¿Cuál es el mínimo y máximo de tareas del backend?
5. ¿Cómo recibe el backend la URL de la base de datos?

### 10.4 — Validar los Templates

```bash
# Validar cada template localmente
aws cloudformation validate-template --template-body file://cloudformation/networking.yaml
aws cloudformation validate-template --template-body file://cloudformation/database.yaml
aws cloudformation validate-template --template-body file://cloudformation/containers.yaml
aws cloudformation validate-template --template-body file://cloudformation/main.yaml
```

### 10.5 — Desplegar Manualmente (sin pipeline)

```bash
# Paso 1: Subir templates hijos a S3
aws s3 mb s3://ecommerce-cfn-templates-$(aws sts get-caller-identity --query Account --output text)

aws s3 cp cloudformation/ \
  s3://ecommerce-cfn-templates-$(aws sts get-caller-identity --query Account --output text)/cloudformation/ \
  --recursive

# Paso 2: Desplegar el stack principal
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_URL="https://s3.amazonaws.com/ecommerce-cfn-templates-${ACCOUNT_ID}"

aws cloudformation create-stack \
  --stack-name ecommerce-stack \
  --template-body file://cloudformation/main.yaml \
  --parameters \
    ParameterKey=EnvironmentName,ParameterValue=ecommerce \
    ParameterKey=DBMasterPassword,ParameterValue=MiPasswordSeguro123 \
    ParameterKey=BackendImageUri,ParameterValue=${ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/ecommerce-backend:latest \
    ParameterKey=FrontendImageUri,ParameterValue=${ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com/ecommerce-frontend:latest \
    ParameterKey=TemplatesBucketUrl,ParameterValue=${BUCKET_URL} \
  --capabilities CAPABILITY_NAMED_IAM

# Paso 3: Monitorear el progreso
aws cloudformation describe-stack-events \
  --stack-name ecommerce-stack \
  --query 'StackEvents[0:10].[ResourceType,LogicalResourceId,ResourceStatus]' \
  --output table

# Paso 4: Obtener la URL de la aplicación
aws cloudformation describe-stacks \
  --stack-name ecommerce-stack \
  --query 'Stacks[0].Outputs[?OutputKey==`ApplicationUrl`].OutputValue' \
  --output text
```

### 10.6 — Desplegar el Pipeline CI/CD

```bash
# Este template se despliega UNA VEZ y luego el pipeline se encarga de todo

aws cloudformation create-stack \
  --stack-name ecommerce-pipeline \
  --template-body file://cloudformation/pipeline.yaml \
  --parameters \
    ParameterKey=EnvironmentName,ParameterValue=ecommerce \
    ParameterKey=GitHubOwner,ParameterValue=jvelezb \
    ParameterKey=GitHubRepo,ParameterValue=contenedores_ecommerce \
    ParameterKey=GitHubBranch,ParameterValue=main \
    ParameterKey=GitHubOAuthToken,ParameterValue=TU_TOKEN_GITHUB \
    ParameterKey=DBMasterPassword,ParameterValue=MiPasswordSeguro123 \
  --capabilities CAPABILITY_NAMED_IAM

# Ver la URL del pipeline
aws cloudformation describe-stacks \
  --stack-name ecommerce-pipeline \
  --query 'Stacks[0].Outputs[?OutputKey==`PipelineUrl`].OutputValue' \
  --output text
```

### 10.7 — Flujo del Pipeline CI/CD

Una vez desplegado, el pipeline se ejecuta automáticamente con cada push a `main`:

```
1. SOURCE    → GitHub detecta un push y envía el código
2. BUILD     → CodeBuild:
                 a) Construye imagen Docker del backend
                 b) Construye imagen Docker del frontend
                 c) Sube imágenes a ECR
                 d) Copia templates CloudFormation a S3
3. DEPLOY    → CloudFormation:
                 a) Crea/actualiza el stack de networking
                 b) Crea/actualiza RDS MySQL
                 c) Crea/actualiza ECS Fargate + ALB + Auto Scaling
```

### 10.8 — Verificar el Auto Scaling

```bash
# Ver las políticas de escalado
aws application-autoscaling describe-scaling-policies \
  --service-namespace ecs \
  --query 'ScalingPolicies[].{Name:PolicyName,Type:PolicyType,Metric:TargetTrackingScalingPolicyConfiguration.PredefinedMetricSpecification.PredefinedMetricType}'

# Simular carga para probar el escalado
# (necesitas instalar 'hey' o 'ab')
# brew install hey
hey -n 10000 -c 100 http://<ALB_DNS>/api/health

# Observar el escalado
watch -n 5 "aws ecs describe-services \
  --cluster ecommerce-cluster \
  --services ecommerce-backend \
  --query 'services[0].{desired:desiredCount,running:runningCount}'"
```

### 10.9 — Monitorear con CloudWatch

```bash
# Ver logs del backend
aws logs tail /ecs/ecommerce/backend --follow

# Ver métricas de CPU del servicio ECS
aws cloudwatch get-metric-statistics \
  --namespace AWS/ECS \
  --metric-name CPUUtilization \
  --dimensions Name=ClusterName,Value=ecommerce-cluster Name=ServiceName,Value=ecommerce-backend \
  --start-time $(date -u -v-1H +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Average
```

### 10.10 — Limpiar Todos los Recursos

```bash
# IMPORTANTE: Eliminar en orden inverso

# 1. Eliminar el stack principal (networking + db + containers)
aws cloudformation delete-stack --stack-name ecommerce-stack

# 2. Esperar a que termine
aws cloudformation wait stack-delete-complete --stack-name ecommerce-stack

# 3. Eliminar el pipeline
aws cloudformation delete-stack --stack-name ecommerce-pipeline

# 4. Limpiar ECR (las imágenes)
aws ecr delete-repository --repository-name ecommerce-backend --force
aws ecr delete-repository --repository-name ecommerce-frontend --force

# 5. Eliminar buckets S3
aws s3 rb s3://ecommerce-pipeline-artifacts-$(aws sts get-caller-identity --query Account --output text) --force
aws s3 rb s3://ecommerce-cfn-templates-$(aws sts get-caller-identity --query Account --output text) --force
```

---

## Resumen de Recursos Creados

| Template | Recursos |
|----------|----------|
| **networking.yaml** | VPC, 6 Subnets, IGW, NAT Gateway, 2 Route Tables, 3 Security Groups |
| **database.yaml** | RDS MySQL (db.t3.micro), DB Subnet Group, Security Group |
| **containers.yaml** | ECS Cluster, 2 Task Definitions, 2 Services, ALB, 2 Target Groups, Auto Scaling |
| **pipeline.yaml** | CodePipeline, CodeBuild, 2 ECR Repos, S3 Buckets, IAM Roles |

---

## Diagrama de Seguridad (Security Groups)

```
Internet → [Frontend SG: 80, 443] → ALB
                                      ↓
           [Backend SG: 5000 desde Frontend SG] → ECS Fargate
                                                      ↓
           [Database SG: 3306 desde Backend SG] → RDS MySQL
```

Cada capa solo acepta tráfico de la capa anterior. La base de datos nunca es accesible desde internet.

---

## Verificación
Deberías poder:
- [ ] Explicar la estructura de un template CloudFormation
- [ ] Entender cómo funcionan los nested stacks
- [ ] Validar templates con `aws cloudformation validate-template`
- [ ] Desplegar manualmente un stack con `create-stack`
- [ ] Configurar un pipeline CI/CD con CodePipeline
- [ ] Entender el flujo: GitHub → CodeBuild → ECR → CloudFormation → ECS
- [ ] Verificar el Auto Scaling bajo carga
- [ ] Monitorear logs y métricas con CloudWatch
- [ ] Limpiar todos los recursos de AWS correctamente
