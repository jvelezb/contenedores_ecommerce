# Módulo 9: Seguridad en Docker

## Objetivo
Aprender las mejores prácticas de seguridad para contenedores Docker, desde la construcción de imágenes hasta la ejecución en producción.

---

## Conceptos

- **Principio de mínimo privilegio**: Ejecutar contenedores con los permisos mínimos necesarios
- **Usuario no-root**: Nunca ejecutar procesos como root dentro del contenedor
- **Escaneo de vulnerabilidades**: Detectar paquetes con vulnerabilidades conocidas
- **Secretos**: Datos sensibles (contraseñas, tokens) que no deben estar en imágenes
- **Superficie de ataque**: Mientras más pequeña la imagen, menos vectores de ataque

---

## Ejercicios

### 9.1 — El Peligro de Ejecutar como Root

```bash
# Verificar quién ejecuta el proceso en el contenedor de desarrollo
docker compose exec backend whoami
# Resultado: root (¡peligroso!)

# Verificar en la imagen de producción
docker run --rm ecom-backend:prod whoami
# Resultado: appuser (seguro)
```

**Pregunta**: ¿Por qué es peligroso ejecutar como root? Si un atacante explota una vulnerabilidad en la app, ¿qué podría hacer como root vs. como usuario sin privilegios?

### 9.2 — Crear un Usuario No-Root en el Dockerfile

Examina `backend/Dockerfile.prod`:

```dockerfile
# Crear un usuario sin privilegios por seguridad
RUN groupadd -r appuser && useradd -r -g appuser appuser

# ... copiar archivos ...

# Cambiar a usuario sin privilegios
USER appuser
```

**Ejercicio**: Modifica `backend/Dockerfile` (desarrollo) para también usar un usuario no-root:

```dockerfile
# Agregar antes del CMD:
RUN groupadd -r devuser && useradd -r -g devuser devuser
USER devuser
```

Reconstruye y verifica:
```bash
docker compose up --build -d
docker compose exec backend whoami
```

### 9.3 — Secretos: Lo que NUNCA Debes Hacer

```bash
# MAL: Ver el historial de capas de una imagen
docker history ecom-backend:v1

# Si pusiste secretos con ENV o COPY .env, ¡son visibles aquí!
```

**Demostración del problema**:
```dockerfile
# ❌ NUNCA hagas esto:
ENV DATABASE_PASSWORD=mi_password_secreto
COPY .env /app/.env
RUN echo "password=secreto" > /app/config.txt
```

```bash
# Un atacante puede extraer secretos así:
docker run --rm ecom-backend:v1 cat /app/.env 2>/dev/null || echo "Bien: .env no existe en la imagen"
```

**Formas correctas de manejar secretos**:
```bash
# ✅ Variables de entorno en tiempo de ejecución (no en build)
docker run -e DATABASE_URL="mysql+pymysql://..." mi-imagen

# ✅ Archivo .env con Docker Compose (no se incluye en la imagen)
# docker-compose.yml lee de .env automáticamente

# ✅ Docker Secrets (para Docker Swarm)
echo "mi_secreto" | docker secret create db_password -
```

### 9.4 — Escaneo de Vulnerabilidades

```bash
# Construir la imagen de producción
docker build -t ecom-backend:prod -f backend/Dockerfile.prod backend/

# Escanear con Docker Scout (incluido en Docker Desktop)
docker scout cves ecom-backend:prod

# Si no tienes Scout, usa Trivy (herramienta gratuita)
# brew install trivy
# trivy image ecom-backend:prod
```

**Pregunta**: ¿Cuántas vulnerabilidades encontraste? ¿De qué severidad? ¿Cuáles vienen de la imagen base vs. de tus dependencias?

### 9.5 — Reducir la Superficie de Ataque

```bash
# Comparar tamaños de imagen base
docker pull python:3.12
docker pull python:3.12-slim
docker pull python:3.12-alpine

docker images python --format "{{.Tag}}\t{{.Size}}"
```

| Imagen | Tamaño aprox. | Paquetes incluidos |
|--------|--------------|-------------------|
| python:3.12 | ~1 GB | Compiladores, herramientas, libs |
| python:3.12-slim | ~150 MB | Solo lo esencial |
| python:3.12-alpine | ~50 MB | Mínimo (musl libc, no glibc) |

**Pregunta**: ¿Por qué no siempre usamos alpine? (Pista: compatibilidad con paquetes C)

### 9.6 — Limitar Recursos del Contenedor

```bash
# Ejecutar con límites de memoria y CPU
docker run --rm \
  --memory=256m \
  --cpus=0.5 \
  ecom-backend:prod python -c "print('Ejecutando con recursos limitados')"

# Verificar los límites
docker stats --no-stream
```

En Docker Compose:
```yaml
services:
  backend:
    deploy:
      resources:
        limits:
          memory: 512M
          cpus: '1.0'
        reservations:
          memory: 256M
          cpus: '0.5'
```

**Pregunta**: ¿Por qué es importante limitar recursos? (Pista: ataques de denegación de servicio)

### 9.7 — Sistema de Archivos de Solo Lectura

```bash
# Ejecutar contenedor con filesystem de solo lectura
docker run --rm \
  --read-only \
  --tmpfs /tmp \
  ecom-backend:prod python -c "
import tempfile, os
# Esto funciona (tmpfs)
with open('/tmp/test.txt', 'w') as f: f.write('ok')
print('Escritura en /tmp: OK')
# Esto falla (filesystem de solo lectura)
try:
    with open('/app/hack.txt', 'w') as f: f.write('malware')
except OSError as e:
    print(f'Escritura en /app: BLOQUEADA - {e}')
"
```

### 9.8 — Redes: Aislar Contenedores

```bash
# Crear redes separadas para frontend y backend
docker network create red-frontend
docker network create red-backend

# El frontend solo puede hablar con el backend
# El backend solo puede hablar con la base de datos
# El frontend NO puede hablar directamente con la base de datos
```

Ejemplo en Docker Compose:
```yaml
services:
  frontend:
    networks:
      - red-frontend
  backend:
    networks:
      - red-frontend
      - red-backend
  # La BD externa solo es accesible desde red-backend

networks:
  red-frontend:
  red-backend:
```

### 9.9 — No Usar la Etiqueta `latest`

```dockerfile
# ❌ MAL: No sabes qué versión estás usando
FROM python:latest

# ✅ BIEN: Versión específica y reproducible
FROM python:3.12-slim

# ✅ MEJOR: Con hash de digest para máxima seguridad
FROM python:3.12-slim@sha256:abc123...
```

```bash
# Obtener el digest de una imagen
docker inspect --format='{{index .RepoDigests 0}}' python:3.12-slim
```

### 9.10 — Auditoría: Inspeccionar un Contenedor en Ejecución

```bash
# Ver los procesos dentro del contenedor
docker compose exec backend ps aux

# Ver las conexiones de red
docker compose exec backend bash -c "apt-get update -qq && apt-get install -y -qq net-tools > /dev/null 2>&1 && netstat -tlnp" 2>/dev/null || \
docker compose exec backend python -c "
import subprocess
result = subprocess.run(['python', '-c', '''
import socket
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.settimeout(1)
for port in [5000, 3306, 80, 443, 8080]:
    try:
        s.connect(('host.docker.internal', port))
        print(f'Puerto {port}: ABIERTO')
        s.close()
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(1)
    except:
        print(f'Puerto {port}: cerrado')
'''], capture_output=True, text=True)
print(result.stdout)
"

# Ver las variables de entorno (¡cuidado con secretos!)
docker compose exec backend env | grep -i "database\|password\|secret\|key"

# Ver los archivos modificados respecto a la imagen original
docker diff $(docker compose ps -q backend)
```

---

## Lista de Verificación de Seguridad para Producción

| # | Práctica | Estado |
|---|----------|--------|
| 1 | Ejecutar como usuario no-root | ☐ |
| 2 | Usar imágenes base slim/alpine | ☐ |
| 3 | Fijar versiones específicas de imágenes | ☐ |
| 4 | No incluir secretos en la imagen | ☐ |
| 5 | Escanear vulnerabilidades regularmente | ☐ |
| 6 | Limitar recursos (CPU/memoria) | ☐ |
| 7 | Usar filesystem de solo lectura cuando sea posible | ☐ |
| 8 | Aislar redes entre servicios | ☐ |
| 9 | Usar `.dockerignore` para excluir archivos sensibles | ☐ |
| 10 | Construcciones multi-etapa para reducir superficie | ☐ |
| 11 | No usar la etiqueta `latest` | ☐ |
| 12 | Mantener imágenes base actualizadas | ☐ |

---

## Resumen de Comandos de Seguridad

| Comando | Propósito |
|---------|-----------|
| `docker scout cves <imagen>` | Escanear vulnerabilidades |
| `docker history <imagen>` | Ver capas (detectar secretos filtrados) |
| `docker inspect <contenedor>` | Inspeccionar configuración |
| `docker stats` | Monitorear uso de recursos |
| `docker diff <contenedor>` | Ver archivos modificados |
| `docker run --read-only` | Filesystem de solo lectura |
| `docker run --memory=256m` | Limitar memoria |
| `docker run --cpus=0.5` | Limitar CPU |

---

## Verificación
Deberías poder:
- [ ] Ejecutar contenedores como usuario no-root
- [ ] Explicar por qué los secretos no deben estar en imágenes
- [ ] Escanear imágenes en busca de vulnerabilidades
- [ ] Limitar recursos de CPU y memoria
- [ ] Usar filesystem de solo lectura
- [ ] Aislar redes entre servicios
- [ ] Auditar un contenedor en ejecución
- [ ] Aplicar la lista de verificación de seguridad completa
