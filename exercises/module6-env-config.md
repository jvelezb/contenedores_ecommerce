# Módulo 6: Variables de Entorno y Configuración

## Objetivo
Aprender a configurar contenedores usando variables de entorno y archivos .env.

---

## Conceptos

- **Variables de entorno**: Pares clave-valor pasados a los contenedores en tiempo de ejecución
- **Archivo .env**: Archivo con variables de entorno, cargado por Docker Compose
- **Sustitución de variables**: Usar la sintaxis `${VAR:-default}` en archivos compose
- **Gestión de secretos**: Mantener datos sensibles fuera de las imágenes

---

## Ejercicios

### 6.1 — Examinar la Configuración Actual

Traza cómo fluyen las variables de entorno a través de la aplicación:

1. `.env.example` define las variables (`DATABASE_URL`)
2. `docker-compose.yml` las referencia con `${DATABASE_URL}`
3. `backend/app/config.py` las lee con `os.environ.get()`

**Pregunta**: Traza el `DATABASE_URL` desde `.env` → `docker-compose.yml` → código Python.

### 6.2 — Cambiar la Conexión a la Base de Datos

```bash
# Edita .env para apuntar a otra base de datos
DATABASE_URL=mysql+pymysql://otro_usuario:otra_pass@host.docker.internal:3306/otra_bd?charset=utf8mb4

# Recrear los servicios
docker compose down
docker compose up --build -d
```

Verifica que el backend se conecta con las nuevas credenciales.

### 6.3 — Sobreescribir Variables en Tiempo de Ejecución

```bash
# Sobreescribir una variable
DATABASE_URL=sqlite:///tmp/test.db docker compose up -d
```

### 6.4 — Inspeccionar el Entorno Dentro de un Contenedor

```bash
docker compose exec backend env | sort
docker compose exec backend env | grep DATABASE
```

### 6.5 — Seguridad: Lo que NO Debes Hacer

```dockerfile
# MAL: ¡Nunca pongas secretos en el Dockerfile!
# ENV DATABASE_URL=mysql+pymysql://root:mipassword@host/db

# MAL: ¡Nunca pongas secretos en las capas de la imagen!
# COPY .env /app/.env
```

**Pregunta**: ¿Por qué son peligrosos estos ejemplos?

```bash
# Cualquiera puede ver las capas de la imagen
docker history ecom-backend:v1
```

### 6.6 — Múltiples Archivos de Entorno

Crea un `docker-compose.override.yml` para desarrollo local:

```yaml
# docker-compose.override.yml
services:
  backend:
    environment:
      FASTAPI_DEBUG: "1"
```

```bash
# Docker Compose fusiona automáticamente los archivos override
docker compose up -d
docker compose exec backend env | grep FASTAPI
```

---

## Mejores Prácticas

| Hacer | No hacer |
|-------|----------|
| Usar archivos `.env` para desarrollo local | Subir `.env` a git |
| Usar `${VAR:-default}` para valores por defecto | Poner secretos en Dockerfiles |
| Pasar secretos en tiempo de ejecución | Incluir secretos en las imágenes |
| Usar diferentes `.env` por ambiente | Compartir credenciales de producción |

---

## Verificación
Deberías poder:
- [ ] Configurar contenedores con variables de entorno
- [ ] Usar archivos .env con Docker Compose
- [ ] Sobreescribir variables en tiempo de ejecución
- [ ] Explicar por qué los secretos nunca deben estar en imágenes Docker
- [ ] Entender cómo MySQL usa variables de entorno para inicialización
