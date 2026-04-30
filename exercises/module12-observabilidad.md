# Módulo 12: Monitoreo y Observabilidad con CloudWatch

## Objetivo
Configurar monitoreo completo de la aplicación e-commerce en producción:
logs centralizados, métricas personalizadas, alarmas automáticas y un dashboard
visual — todo desplegado con CloudFormation.

---

## Arquitectura de Observabilidad

```
┌─────────────────────────────────────────────────────────────┐
│                    CloudWatch                                │
│                                                              │
│  ┌──────────┐  ┌──────────────┐  ┌────────────────────┐    │
│  │   LOGS   │  │   MÉTRICAS   │  │     ALARMAS        │    │
│  │          │  │              │  │                    │    │
│  │ Backend  │  │ ECS CPU/Mem  │  │ CPU > 80%    ──┐  │    │
│  │ Frontend │  │ ALB Latencia │  │ Memoria > 85% ─┤  │    │
│  │          │  │ ALB 5xx/4xx  │  │ 5xx > 10     ─┤  │    │
│  │ Metric   │  │ RDS CPU      │  │ Latencia > 2s ┤  │    │
│  │ Filters  │  │ RDS Conexion │  │ RDS CPU > 80% ┤  │    │
│  │ ──────── │  │ RDS Disco    │  │ Disco < 2GB  ─┤  │    │
│  │ 5xx count│  │              │  │ Excepciones  ─┤  │    │
│  │ 4xx count│  │ Personalizad │  │ DB Errors    ─┘  │    │
│  │ Traceback│  │ Http5xxCount │  │        │          │    │
│  │ DB Error │  │ ExceptionCnt │  │        ▼          │    │
│  └──────────┘  └──────────────┘  │   ┌────────┐     │    │
│                                   │   │  SNS   │     │    │
│  ┌────────────────────────────┐  │   │ Email  │     │    │
│  │       DASHBOARD            │  │   └────────┘     │    │
│  │ CPU | Memoria | Tareas     │  └────────────────────┘    │
│  │ Peticiones | Latencia | 5xx│                             │
│  │ RDS CPU | Conexiones | Disco│                            │
│  │ Excepciones | DB Errors    │                             │
│  │ Estado de Alarmas          │                             │
│  └────────────────────────────┘                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Conceptos

- **Log Groups**: Agrupan los logs de un servicio (ej. `/ecs/ecommerce/backend`)
- **Metric Filters**: Extraen métricas numéricas de los logs (ej. contar líneas con "5xx")
- **Alarmas**: Evalúan métricas y disparan acciones cuando cruzan un umbral
- **SNS**: Servicio de notificaciones que envía emails/SMS cuando una alarma se activa
- **Dashboard**: Panel visual con gráficas de métricas en tiempo real

---

## Recursos del Template `observability.yaml`

| Categoría | Recurso | Descripción |
|-----------|---------|-------------|
| **Logs** | BackendLogGroup | Logs del backend (30 días retención) |
| | FrontendLogGroup | Logs del frontend (30 días retención) |
| | ApplicationLogGroup | Logs de aplicación (60 días retención) |
| **Metric Filters** | Backend5xxMetricFilter | Cuenta errores HTTP 5xx en logs |
| | Backend4xxMetricFilter | Cuenta errores HTTP 4xx en logs |
| | BackendExceptionMetricFilter | Cuenta excepciones Python (Traceback) |
| | BackendDBErrorMetricFilter | Cuenta errores de conexión a MySQL |
| **Alarmas ECS** | BackendCPUAlarm | CPU > 80% por 10 min |
| | BackendMemoryAlarm | Memoria > 85% por 10 min |
| | BackendRunningTasksAlarm | 0 tareas en ejecución (servicio caído) |
| **Alarmas ALB** | ALB5xxAlarm | Más de 10 errores 5xx en 5 min |
| | ALBLatencyAlarm | Latencia promedio > 2 segundos |
| | ALBUnhealthyAlarm | Targets no saludables |
| **Alarmas RDS** | RDSCPUAlarm | CPU > 80% por 15 min |
| | RDSFreeStorageAlarm | Disco libre < 2 GB |
| | RDSConnectionsAlarm | Conexiones > 50 (cerca del límite) |
| **Alarmas Logs** | BackendExceptionAlarm | Más de 5 excepciones en 5 min |
| | BackendDBErrorAlarm | Más de 3 errores de BD en 5 min |
| **Dashboard** | EcommerceDashboard | Panel con 12 widgets organizados por sección |
| **SNS** | AlertTopic | Tópico que envía emails cuando hay alarmas |

---

## Ejercicios

### 12.1 — Desplegar la Observabilidad

```bash
# Validar el template
aws cloudformation validate-template \
  --template-body file://cloudformation/observability.yaml

# Desplegar (reemplaza los valores con los de tu ambiente)
aws cloudformation create-stack \
  --stack-name ecommerce-observability \
  --template-body file://cloudformation/observability.yaml \
  --parameters \
    ParameterKey=EnvironmentName,ParameterValue=ecommerce \
    ParameterKey=ECSClusterName,ParameterValue=ecommerce-cluster \
    ParameterKey=BackendServiceName,ParameterValue=ecommerce-backend \
    ParameterKey=FrontendServiceName,ParameterValue=ecommerce-frontend \
    ParameterKey=LoadBalancerFullName,ParameterValue=app/ecommerce-alb/abc123 \
    ParameterKey=BackendTargetGroupFullName,ParameterValue=targetgroup/ecommerce-backend-tg/def456 \
    ParameterKey=RDSInstanceIdentifier,ParameterValue=ecommerce-mysql \
    ParameterKey=AlertEmail,ParameterValue=tu-email@ejemplo.com

# Confirmar la suscripción SNS (revisa tu email)
```

### 12.2 — Explorar el Dashboard

```bash
# Obtener la URL del dashboard
aws cloudformation describe-stacks \
  --stack-name ecommerce-observability \
  --query 'Stacks[0].Outputs[?OutputKey==`DashboardUrl`].OutputValue' \
  --output text
```

Abre la URL en tu navegador. El dashboard tiene 5 secciones:

1. **Backend ECS**: CPU, Memoria, Tareas en ejecución vs deseadas
2. **ALB**: Peticiones/min, Latencia (promedio + p99), Errores HTTP (2xx/4xx/5xx)
3. **RDS MySQL**: CPU, Conexiones activas, Espacio libre en disco
4. **Métricas de Logs**: Excepciones Python, Errores de BD, Errores HTTP desde logs
5. **Estado de Alarmas**: Vista consolidada de las 11 alarmas

### 12.3 — Entender los Metric Filters

Los Metric Filters extraen métricas de los logs de texto:

```
Log del backend:
  INFO: 172.18.0.4:53196 - "GET /api/productos HTTP/1.0" 200 OK
  INFO: 172.18.0.4:53198 - "POST /api/comprar HTTP/1.0" 500 Internal Server Error
  ERROR: Traceback (most recent call last):
  ERROR:   File "/app/routes.py", line 45, in comprar
  ERROR: sqlalchemy.exc.OperationalError: Can't connect to MySQL server

Metric Filters detectan:
  → Http5xxCount +1  (por "HTTP/1" 5)
  → PythonExceptionCount +1  (por "Traceback")
  → DatabaseErrorCount +1  (por "OperationalError" o "Can't connect")
```

**Ejercicio**: Consultar las métricas personalizadas:

```bash
# Ver métricas del namespace personalizado
aws cloudwatch list-metrics \
  --namespace "ecommerce/Backend"

# Obtener datos de excepciones de la última hora
aws cloudwatch get-metric-statistics \
  --namespace "ecommerce/Backend" \
  --metric-name PythonExceptionCount \
  --start-time $(date -u -v-1H +%Y-%m-%dT%H:%M:%S) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%S) \
  --period 300 \
  --statistics Sum
```

### 12.4 — Probar las Alarmas

```bash
# Ver el estado actual de todas las alarmas
aws cloudwatch describe-alarms \
  --alarm-name-prefix "ecommerce-" \
  --query 'MetricAlarms[].{Nombre:AlarmName,Estado:StateValue}' \
  --output table
```

**Simular una alarma** (generar errores 5xx):

```bash
# Enviar peticiones a un endpoint que no existe (genera 404/500)
for i in $(seq 1 20); do
  curl -s -o /dev/null -w "%{http_code}\n" http://<ALB_DNS>/api/no-existe
done

# Esperar 5 minutos y verificar la alarma
aws cloudwatch describe-alarms \
  --alarm-names "ecommerce-alb-5xx-high" \
  --query 'MetricAlarms[0].StateValue'
```

### 12.5 — Consultar Logs con CloudWatch Insights

```bash
# Buscar errores en los últimos 30 minutos
aws logs start-query \
  --log-group-name "/ecs/ecommerce/backend" \
  --start-time $(date -u -v-30M +%s) \
  --end-time $(date -u +%s) \
  --query-string 'fields @timestamp, @message | filter @message like /ERROR|Traceback|500/ | sort @timestamp desc | limit 20'

# Obtener resultados (esperar unos segundos)
aws logs get-query-results --query-id <QUERY_ID>
```

**Queries útiles de CloudWatch Insights**:

```sql
-- Top 10 endpoints más lentos
fields @timestamp, @message
| parse @message '"* /api/* HTTP/*" * *' as method, path, proto, status, extra
| filter status = "200"
| stats count() as requests by path
| sort requests desc
| limit 10

-- Errores agrupados por tipo
fields @timestamp, @message
| filter @message like /ERROR|Exception|Traceback/
| stats count() as total by @message
| sort total desc
| limit 10

-- Peticiones por minuto
fields @timestamp
| stats count() as rpm by bin(1m)
| sort @timestamp desc
```

### 12.6 — Configurar Retención de Logs

```bash
# Ver la retención actual
aws logs describe-log-groups \
  --log-group-name-prefix "/ecs/ecommerce" \
  --query 'logGroups[].{Nombre:logGroupName,Retencion:retentionInDays}'

# Cambiar retención (ej. 7 días para desarrollo, 90 para producción)
aws logs put-retention-policy \
  --log-group-name "/ecs/ecommerce/backend" \
  --retention-in-days 90
```

### 12.7 — Logs en Tiempo Real

```bash
# Seguir los logs del backend en tiempo real
aws logs tail "/ecs/ecommerce/backend" --follow

# Filtrar solo errores en tiempo real
aws logs tail "/ecs/ecommerce/backend" --follow \
  --filter-pattern "ERROR"

# Filtrar peticiones a un endpoint específico
aws logs tail "/ecs/ecommerce/backend" --follow \
  --filter-pattern '"/api/comprar"'
```

### 12.8 — Exportar Logs a S3 (Archivo)

```bash
# Crear bucket para archivo de logs
aws s3 mb s3://ecommerce-logs-archive-$(aws sts get-caller-identity --query Account --output text)

# Exportar logs del último mes a S3
aws logs create-export-task \
  --log-group-name "/ecs/ecommerce/backend" \
  --from $(date -u -v-30d +%s)000 \
  --to $(date -u +%s)000 \
  --destination "ecommerce-logs-archive-$(aws sts get-caller-identity --query Account --output text)" \
  --destination-prefix "backend-logs"
```

### 12.9 — Alarma Compuesta (Múltiples Condiciones)

Crear una alarma que se active solo cuando CPU Y memoria están altas:

```bash
aws cloudwatch put-composite-alarm \
  --alarm-name "ecommerce-backend-critical" \
  --alarm-description "CPU Y Memoria del backend están altas simultáneamente" \
  --alarm-rule 'ALARM("ecommerce-backend-cpu-high") AND ALARM("ecommerce-backend-memory-high")' \
  --alarm-actions "arn:aws:sns:us-east-1:$(aws sts get-caller-identity --query Account --output text):ecommerce-alerts"
```

### 12.10 — Limpiar Recursos

```bash
# Eliminar el stack de observabilidad
aws cloudformation delete-stack --stack-name ecommerce-observability
aws cloudformation wait stack-delete-complete --stack-name ecommerce-observability

# Eliminar alarma compuesta (si la creaste)
aws cloudwatch delete-alarms --alarm-names "ecommerce-backend-critical"

# Eliminar bucket de archivo de logs
aws s3 rb s3://ecommerce-logs-archive-$(aws sts get-caller-identity --query Account --output text) --force
```

---

## Resumen de Alarmas y Umbrales

| Alarma | Métrica | Umbral | Período | Acción |
|--------|---------|--------|---------|--------|
| CPU Backend | ECS CPUUtilization | > 80% | 10 min | Email |
| Memoria Backend | ECS MemoryUtilization | > 85% | 10 min | Email |
| Servicio Caído | ECS RunningTaskCount | < 1 | 2 min | Email |
| Errores 5xx | ALB HTTPCode_Target_5XX | > 10 | 5 min | Email |
| Latencia Alta | ALB TargetResponseTime | > 2s | 10 min | Email |
| Targets Enfermos | ALB UnHealthyHostCount | ≥ 1 | 2 min | Email |
| CPU RDS | RDS CPUUtilization | > 80% | 15 min | Email |
| Disco RDS | RDS FreeStorageSpace | < 2 GB | 5 min | Email |
| Conexiones RDS | RDS DatabaseConnections | > 50 | 10 min | Email |
| Excepciones | Custom PythonExceptionCount | > 5 | 5 min | Email |
| Errores BD | Custom DatabaseErrorCount | > 3 | 5 min | Email |

---

## Verificación
Deberías poder:
- [ ] Desplegar el stack de observabilidad con CloudFormation
- [ ] Navegar el dashboard de CloudWatch con 12 widgets
- [ ] Explicar cómo los Metric Filters extraen métricas de logs
- [ ] Consultar logs con CloudWatch Insights
- [ ] Seguir logs en tiempo real con `aws logs tail`
- [ ] Verificar el estado de las 11 alarmas
- [ ] Simular una alarma y recibir notificación por email
- [ ] Crear una alarma compuesta con múltiples condiciones
- [ ] Exportar logs a S3 para archivo
- [ ] Limpiar todos los recursos correctamente
