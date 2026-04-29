# Módulo 2: Construir el Contenedor del Backend

## Objetivo
Escribir un Dockerfile para el backend Python FastAPI y entender cada instrucción.

---

## Conceptos

- **FROM**: Establece la imagen base
- **WORKDIR**: Establece el directorio de trabajo dentro del contenedor
- **COPY**: Copia archivos del host al contenedor
- **RUN**: Ejecuta un comando durante la construcción
- **EXPOSE**: Documenta qué puerto escucha el contenedor
- **CMD**: Comando por defecto cuando el contenedor inicia

---

## Ejercicios

### 2.1 — Examinar el Dockerfile

Abre `backend/Dockerfile` y lee cada comentario. Responde:

1. ¿Por qué usamos `python:3.12-slim` en vez de `python:3.12`?
2. ¿Por qué copiamos `requirements.txt` antes de copiar el resto del código?
3. ¿Qué hace `--no-cache-dir` en el comando pip install?
4. ¿Qué hace `--reload` en el comando de Uvicorn?

### 2.2 — Construir la Imagen

```bash
cd backend

# Construir la imagen y etiquetarla
docker build -t ecom-backend:v1 .

# Listar imágenes para verla
docker images | grep ecom-backend
```

**Pregunta**: ¿Cuánto pesa la imagen? Anota esto para comparar en el Módulo 7.

### 2.3 — Ejecutar el Backend (¡Va a fallar!)

```bash
docker run -p 5000:5000 ecom-backend:v1
```

**Pregunta**: ¿Por qué falla? (Pista: necesita una base de datos)

### 2.4 — Ejecutar con Variable de Entorno

```bash
# Por ahora, verifiquemos que el contenedor inicia
# Usaremos SQLite temporalmente
docker run -p 5000:5000 \
  -e DATABASE_URL=sqlite:///tmp/test.db \
  ecom-backend:v1
```

Abre http://localhost:5000/api/health — deberías ver `{"status":"healthy","database":"mysql","framework":"fastapi"}`

FastAPI también genera documentación interactiva automáticamente:
- Swagger UI: http://localhost:5000/docs
- ReDoc: http://localhost:5000/redoc

### 2.5 — Explorar el Contenedor en Ejecución

```bash
# En otra terminal, encuentra el contenedor
docker ps

# Obtener una terminal dentro del contenedor
docker exec -it <container_id> bash

# Dentro del contenedor:
ls /app
pip list
python --version
cat /etc/os-release
exit
```

### 2.6 — Experimento de Caché de Capas

```bash
# Modifica app/routes.py (agrega un comentario)
# Reconstruye la imagen
docker build -t ecom-backend:v2 .
```

**Pregunta**: ¿Qué pasos se cachearon? ¿Cuáles se re-ejecutaron?
Ahora modifica `requirements.txt` y reconstruye. ¿Qué pasa?

### 2.7 — El Archivo .dockerignore

Abre `backend/.dockerignore`.

**Pregunta**: ¿Por qué excluimos `__pycache__`, `.git` y `.venv`?

---

## Instrucciones Clave del Dockerfile

| Instrucción | Propósito |
|-------------|-----------|
| `FROM` | Imagen base |
| `WORKDIR` | Establecer directorio de trabajo |
| `COPY` | Copiar archivos a la imagen |
| `RUN` | Ejecutar comando de construcción |
| `EXPOSE` | Documentar puerto |
| `CMD` | Comando de ejecución por defecto |
| `ENV` | Establecer variable de entorno |
| `ARG` | Variable de tiempo de construcción |

---

## Verificación
Deberías poder:
- [ ] Escribir un Dockerfile desde cero
- [ ] Construir y etiquetar una imagen
- [ ] Entender el caché de capas
- [ ] Usar `docker exec` para inspeccionar un contenedor en ejecución
- [ ] Explicar cada instrucción del Dockerfile
