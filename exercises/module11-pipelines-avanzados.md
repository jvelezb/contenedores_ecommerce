# Módulo 11: Pipelines CI/CD Avanzados — Despliegue por Servicio

## Objetivo
Implementar pipelines CI/CD independientes para cada capa de la aplicación:
infraestructura, base de datos (con migraciones), backend (canary deployment)
y frontend (contenedor + S3/CloudFront).

---

## Arquitectura de Pipelines

```
┌─────────────────────────────────────────────────────────────────┐
│                    4 PIPELINES INDEPENDIENTES                    │
│                                                                  │
│  ┌──────────────────┐  ┌──────────────────┐                     │
│  │ 1. INFRA PIPELINE│  │ 2. DB PIPELINE   │                     │
│  │                  │  │                  │                     │
│  │ GitHub → Build → │  │ GitHub → CFN →   │                     │
│  │ S3 → CloudForm.  │  │ CodeBuild        │                     │
│  │                  │  │ (migraciones)    │                     │
│  │ Despliega:       │  │                  │                     │
│  │ • VPC + Subnets  │  │ Despliega:       │                     │
│  │ • Security Groups│  │ • RDS MySQL      │                     │
│  │ • IGW + NAT      │  │ • Carga inicial  │                     │
│  └──────────────────┘  │ • Migraciones    │                     │
│                        └──────────────────┘                     │
│                                                                  │
│  ┌──────────────────┐  ┌──────────────────┐                     │
│  │ 3. BACKEND PIPE  │  │ 4. FRONTEND PIPE │                     │
│  │                  │  │                  │                     │
│  │ GitHub → Build → │  │ GitHub → Build → │                     │
│  │ ECR → CodeDeploy │  │ ECR + S3 →       │                     │
│  │                  │  │ CloudFront       │                     │
│  │ Estrategia:      │  │                  │                     │
│  │ 🐤 CANARY        │  │ Despliega en:    │                     │
│  │ 10% → 10min →    │  │ • ECS (contenedor)│                    │
│  │ 100%             │  │ • S3 (estático)  │                     │
│  │                  │  │ • CloudFront CDN │                     │
│  │ Auto-rollback si │  │                  │                     │
│  │ hay errores      │  │ Invalida caché   │                     │
│  └──────────────────┘  └──────────────────┘                     │
└─────────────────────────────────────────────────────────────────┘
```

---

## Conceptos Nuevos

- **Canary Deployment**: Enviar un porcentaje pequeño del tráfico (10%) a la nueva versión. Si no hay errores después de un período (10 min), migrar el 100%.
- **Blue/Green con CodeDeploy**: Dos target groups (blue=actual, green=nueva versión). CodeDeploy controla el cambio de tráfico.
- **Migraciones de BD**: Scripts SQL versionados que se ejecutan en orden. Una tabla `_migrations` registra cuáles ya se ejecutaron.
- **S3 Static Hosting**: Servir archivos HTML/CSS/JS directamente desde S3 sin contenedores.
- **CloudFront**: CDN que cachea el frontend y enruta `/api/*` al backend.

---

## Estructura de Archivos

```
cloudformation/pipelines/
├── infra-pipeline.yaml       ← Pipeline de infraestructura (VPC, subnets)
├── database-pipeline.yaml    ← Pipeline de BD (RDS + migraciones)
├── backend-pipeline.yaml     ← Pipeline del backend (ECR + canary deploy)
└── frontend-pipeline.yaml    ← Pipeline del frontend (ECR + S3 + CloudFront)

database/migrations/
├── 001_add_detalle_pedido_precio.sql
├── 002_xxx.sql               ← Agregar más migraciones aquí
└── ...
```

---

## Ejercicios

### 11.1 — Entender la Separación de Pipelines

**Pregunta**: ¿Por qué separar en 4 pipelines en vez de uno solo?

Ventajas:
1. Un cambio en el frontend no redespliega la base de datos
2. Cada equipo puede desplegar independientemente
3. Rollback granular por servicio
4. Tiempos de despliegue más cortos

### 11.2 — Pipeline de Infraestructura

Examina `cloudformation/pipelines/infra-pipeline.yaml`:

```bash
# Validar el template
aws cloudformation validate-template \
  --template-body file://cloudformation/pipelines/infra-pipeline.yaml

# Desplegar el pipeline de infraestructura
aws cloudformation create-stack \
  --stack-name ecommerce-infra-pipeline \
  --template-body file://cloudformation/pipelines/infra-pipeline.yaml \
  --parameters \
    ParameterKey=GitHubOwner,ParameterValue=jvelezb \
    ParameterKey=GitHubOAuthToken,ParameterValue=TU_TOKEN \
    ParameterKey=DBMasterPassword,ParameterValue=MiPassword123 \
  --capabilities CAPABILITY_NAMED_IAM
```

**Pregunta**: ¿Qué recursos crea este pipeline? ¿En qué orden?

### 11.3 — Pipeline de Base de Datos con Migraciones

Examina `cloudformation/pipelines/database-pipeline.yaml`:

**Flujo de migraciones**:
```
1. ¿La BD tiene tablas?
   ├── NO → Ejecutar carga inicial (ecommerce_practica.sql + procedimientos)
   └── SÍ → Buscar migraciones pendientes

2. Para cada archivo en database/migrations/*.sql (ordenados):
   ├── ¿Ya se ejecutó? (tabla _migrations)
   │   ├── SÍ → Saltar
   │   └── NO → Ejecutar y registrar
```

**Ejercicio**: Crear una nueva migración:

```bash
# Crear archivo de migración
cat > database/migrations/002_add_index_productos_nombre.sql << 'EOF'
-- Migración 002: Agregar índice al nombre de productos para búsquedas
CREATE INDEX idx_productos_nombre ON Productos(nombre);
EOF

# Hacer commit y push — el pipeline ejecutará la migración automáticamente
git add database/migrations/
git commit -m "feat(db): Agregar índice a Productos.nombre"
git push
```

**Pregunta**: ¿Qué pasa si una migración falla a la mitad? ¿Cómo lo manejarías?

### 11.4 — Canary Deployment del Backend

Examina `cloudformation/pipelines/backend-pipeline.yaml`:

**Flujo del Canary**:
```
Minuto 0:   [Blue: 100%] ──────── [Green: 0%]     ← Versión actual
Minuto 1:   [Blue: 90%]  ──────── [Green: 10%]    ← 10% al canary
Minuto 10:  Verificación de salud...
            ├── ✅ Sin errores → [Blue: 0%] [Green: 100%]  ← Migración completa
            └── ❌ Errores     → [Blue: 100%] [Green: 0%]  ← Auto-rollback
```

**Componentes clave**:
- **2 Target Groups**: Blue (producción) y Green (canary)
- **2 Listeners**: Puerto 80 (producción) y 8080 (pruebas)
- **CodeDeploy**: Controla el cambio de tráfico con `ECSCanary10Percent10Minutes`
- **Auto-rollback**: Si el health check falla, revierte automáticamente

```bash
# Desplegar el pipeline del backend
aws cloudformation create-stack \
  --stack-name ecommerce-backend-pipeline \
  --template-body file://cloudformation/pipelines/backend-pipeline.yaml \
  --parameters \
    ParameterKey=GitHubOwner,ParameterValue=jvelezb \
    ParameterKey=GitHubOAuthToken,ParameterValue=TU_TOKEN \
    ParameterKey=VpcId,ParameterValue=vpc-xxx \
    ParameterKey=BackendSubnet1,ParameterValue=subnet-xxx \
    ParameterKey=BackendSubnet2,ParameterValue=subnet-xxx \
    ParameterKey=FrontendSubnet1,ParameterValue=subnet-xxx \
    ParameterKey=FrontendSubnet2,ParameterValue=subnet-xxx \
    ParameterKey=BackendSecurityGroup,ParameterValue=sg-xxx \
    ParameterKey=FrontendSecurityGroup,ParameterValue=sg-xxx \
    ParameterKey=DatabaseEndpoint,ParameterValue=ecommerce-mysql.xxx.rds.amazonaws.com \
    ParameterKey=DBMasterPassword,ParameterValue=MiPassword123 \
  --capabilities CAPABILITY_NAMED_IAM
```

### 11.5 — Monitorear un Canary Deployment

```bash
# Ver el estado del despliegue canary
aws deploy list-deployments \
  --application-name ecommerce-backend-deploy \
  --deployment-group-name ecommerce-backend-canary

# Ver detalles de un despliegue específico
aws deploy get-deployment --deployment-id d-XXXXXXXXX

# Ver el tráfico actual entre Blue y Green
aws elbv2 describe-target-health \
  --target-group-arn <blue-tg-arn>

aws elbv2 describe-target-health \
  --target-group-arn <green-tg-arn>
```

### 11.6 — Probar el Listener de Pruebas

Durante un canary deployment, puedes probar la nueva versión directamente:

```bash
# Puerto 80 = versión actual (Blue)
curl http://<ALB_DNS>:80/api/health

# Puerto 8080 = nueva versión (Green/Canary)
curl http://<ALB_DNS>:8080/api/health
```

### 11.7 — Pipeline del Frontend (Doble Despliegue)

Examina `cloudformation/pipelines/frontend-pipeline.yaml`:

**Dos destinos de despliegue**:

| Destino | Propósito | URL |
|---------|-----------|-----|
| ECS Fargate | Contenedor Nginx con proxy reverso a `/api` | ALB DNS |
| S3 + CloudFront | Archivos estáticos con CDN global | CloudFront URL |

**Flujo**:
```
1. CodeBuild construye imagen Docker → ECR
2. CodeBuild sube frontend/static/ → S3
3. CodeBuild invalida caché de CloudFront
4. CodeBuild actualiza servicio ECS
```

```bash
# Desplegar el pipeline del frontend
aws cloudformation create-stack \
  --stack-name ecommerce-frontend-pipeline \
  --template-body file://cloudformation/pipelines/frontend-pipeline.yaml \
  --parameters \
    ParameterKey=GitHubOwner,ParameterValue=jvelezb \
    ParameterKey=GitHubOAuthToken,ParameterValue=TU_TOKEN \
    ParameterKey=VpcId,ParameterValue=vpc-xxx \
    ParameterKey=FrontendSubnet1,ParameterValue=subnet-xxx \
    ParameterKey=FrontendSubnet2,ParameterValue=subnet-xxx \
    ParameterKey=FrontendSecurityGroup,ParameterValue=sg-xxx \
    ParameterKey=ECSClusterName,ParameterValue=ecommerce-cluster \
    ParameterKey=BackendALBUrl,ParameterValue=http://internal-ecommerce-backend-alb-xxx.us-east-1.elb.amazonaws.com \
  --capabilities CAPABILITY_NAMED_IAM
```

### 11.8 — Verificar el Frontend en S3

```bash
# Obtener la URL del sitio estático
aws cloudformation describe-stacks \
  --stack-name ecommerce-frontend-pipeline \
  --query 'Stacks[0].Outputs'

# Probar el sitio estático
curl -I https://<CLOUDFRONT_DOMAIN>/index.html

# Ver los archivos en S3
aws s3 ls s3://ecommerce-frontend-<ACCOUNT_ID>/
```

### 11.9 — Orden de Despliegue Completo

Para un despliegue desde cero, ejecutar los pipelines en este orden:

```
1. infra-pipeline      → Crea VPC, subnets, security groups
2. database-pipeline   → Crea RDS, ejecuta carga inicial
3. backend-pipeline    → Crea ECS cluster, servicio backend con canary
4. frontend-pipeline   → Crea servicio frontend + S3 + CloudFront
```

Para actualizaciones posteriores, cada pipeline se ejecuta independientemente.

### 11.10 — Limpiar Recursos

```bash
# Eliminar en orden inverso
aws cloudformation delete-stack --stack-name ecommerce-frontend-pipeline
aws cloudformation wait stack-delete-complete --stack-name ecommerce-frontend-pipeline

aws cloudformation delete-stack --stack-name ecommerce-backend-pipeline
aws cloudformation wait stack-delete-complete --stack-name ecommerce-backend-pipeline

aws cloudformation delete-stack --stack-name ecommerce-database-pipeline
aws cloudformation wait stack-delete-complete --stack-name ecommerce-database-pipeline

aws cloudformation delete-stack --stack-name ecommerce-infra-pipeline
aws cloudformation wait stack-delete-complete --stack-name ecommerce-infra-pipeline

# Limpiar buckets S3 (deben estar vacíos para eliminar)
for bucket in infra-artifacts db-artifacts backend-artifacts frontend-artifacts cfn-templates frontend; do
  aws s3 rb s3://ecommerce-${bucket}-$(aws sts get-caller-identity --query Account --output text) --force 2>/dev/null
done
```

---

## Comparación de Estrategias de Despliegue

| Estrategia | Descripción | Riesgo | Rollback |
|------------|-------------|--------|----------|
| **Rolling** | Reemplaza instancias una por una | Medio | Lento |
| **Blue/Green** | Dos ambientes completos, cambio instantáneo | Bajo | Instantáneo |
| **Canary** | Porcentaje pequeño primero, luego todo | Muy bajo | Automático |
| **All-at-once** | Reemplaza todo de golpe | Alto | Manual |

---

## Resumen de Recursos por Pipeline

| Pipeline | Recursos Principales |
|----------|---------------------|
| **Infraestructura** | S3 templates, CodeBuild, CloudFormation (networking) |
| **Base de Datos** | RDS MySQL, CodeBuild (migraciones en VPC), tabla `_migrations` |
| **Backend** | ECR, ECS Fargate, ALB (2 TGs), CodeDeploy (canary), Auto Scaling |
| **Frontend** | ECR, ECS Fargate, S3 bucket, CloudFront CDN, CodeBuild |

---

## Verificación
Deberías poder:
- [ ] Explicar por qué separar pipelines por servicio
- [ ] Desplegar cada pipeline independientemente
- [ ] Entender el flujo de migraciones de base de datos
- [ ] Explicar cómo funciona el canary deployment
- [ ] Diferenciar entre Blue/Green y Canary
- [ ] Probar la nueva versión via el listener de pruebas (8080)
- [ ] Entender el doble despliegue del frontend (ECS + S3)
- [ ] Monitorear un despliegue canary en progreso
- [ ] Limpiar todos los recursos en el orden correcto
