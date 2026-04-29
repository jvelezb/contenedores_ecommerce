# Módulo 7: Construcciones Multi-Etapa y Optimización

## Objetivo
Optimizar imágenes Docker para producción usando construcciones multi-etapa, prácticas de seguridad y reducción de tamaño.

---

## Conceptos

- **Construcciones multi-etapa**: Usar múltiples sentencias FROM para separar construcción y ejecución
- **Optimización de capas**: Minimizar capas y aprovechar el caché
- **Usuario sin privilegios**: Ejecutar contenedores como usuarios no-root
- **Tamaño de imagen**: Imágenes más pequeñas = despliegues más rápidos, menor superficie de ataque

---

## Ejercicios

### 7.1 — Comparar Dockerfiles de Desarrollo vs Producción

Abre ambos archivos lado a lado:
- `backend/Dockerfile` (desarrollo)
- `backend/Dockerfile.prod` (producción)

**Preguntas**:
1. ¿Cuántas etapas tiene el Dockerfile de producción?
2. ¿Por qué instalamos dependencias en una etapa separada?
3. ¿Qué hace el flag `--prefix=/install`?
4. ¿Por qué creamos un usuario sin privilegios?
5. ¿Cuál es la diferencia entre `--reload` (dev) y `--workers 4` (prod)?

### 7.2 — Construir y Comparar Tamaños de Imagen

```bash
cd backend

# Construir imagen de desarrollo
docker build -t ecom-backend:dev .

# Construir imagen de producción
docker build -t ecom-backend:prod -f Dockerfile.prod .

# Comparar tamaños
docker images | grep ecom-backend
```

**Pregunta**: ¿Cuál es la diferencia de tamaño? ¿Por qué?

### 7.3 — Verificar Usuario Sin Privilegios

```bash
# Verificar quién ejecuta en la imagen de dev
docker run --rm ecom-backend:dev whoami

# Verificar quién ejecuta en la imagen de prod
docker run --rm ecom-backend:prod whoami
```

**Pregunta**: ¿Por qué es importante ejecutar como no-root para la seguridad?

### 7.4 — Inspeccionar Capas de la Imagen

```bash
# Ver todas las capas de cada imagen
docker history ecom-backend:dev
docker history ecom-backend:prod
```

**Pregunta**: ¿Qué imagen tiene menos capas? ¿Por qué importa?

### 7.5 — Ejecutar el Stack de Producción

```bash
cd ..  # Volver a la raíz del proyecto

# Usar el archivo compose de producción
docker compose -f docker-compose.prod.yml up --build -d

# Verificar que funciona
curl http://localhost/api/health
```

### 7.6 — Resumen de Técnicas de Optimización

Prueba estas optimizaciones en el Dockerfile de desarrollo:

1. **Combinar comandos RUN** para reducir capas:
```dockerfile
# Antes (2 capas)
RUN apt-get update
RUN apt-get install -y curl

# Después (1 capa)
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
```

2. **Ordenar instrucciones por frecuencia de cambio**:
   - Lo que menos cambia (imagen base, deps del sistema) arriba
   - Lo que más cambia (código de la aplicación) abajo

3. **Usar tags específicos de imagen** (no `latest`):
```dockerfile
# Mal
FROM python:latest

# Bien
FROM python:3.12-slim
```

### 7.7 — Escaneo de Seguridad (Bonus)

```bash
# Usar Docker Scout para escanear vulnerabilidades
docker scout cves ecom-backend:prod
```

---

## Lista de Verificación de Optimización

- [ ] Usar imágenes base slim/alpine
- [ ] Construcciones multi-etapa para separar build y runtime
- [ ] Copiar archivos de dependencias antes del código fuente (caché de capas)
- [ ] Usar `--no-cache-dir` con pip
- [ ] Ejecutar como usuario sin privilegios
- [ ] Usar `.dockerignore` para excluir archivos innecesarios
- [ ] Fijar versiones específicas de imágenes
- [ ] Minimizar el número de capas

---

## Verificación
Deberías poder:
- [ ] Escribir un Dockerfile multi-etapa
- [ ] Reducir significativamente el tamaño de la imagen
- [ ] Ejecutar contenedores como usuarios sin privilegios
- [ ] Explicar la optimización de caché de capas
- [ ] Comparar configuraciones Docker de dev vs prod
