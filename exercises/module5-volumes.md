# Módulo 5: Volúmenes y Persistencia de Datos

## Objetivo
Entender cómo Docker maneja la persistencia de datos usando volúmenes y montajes bind.

---

## Conceptos

- **Volúmenes**: Almacenamiento gestionado por Docker, persiste más allá del ciclo de vida del contenedor
- **Montajes bind**: Mapea un directorio del host dentro del contenedor
- **tmpfs**: Almacenamiento en memoria (solo Linux), se pierde al detener el contenedor
- **Volúmenes nombrados**: Volúmenes con un nombre específico para fácil referencia

---

## Ejercicios

### 5.1 — Montajes Bind para Desarrollo

Mira el servicio backend en `docker-compose.yml`:

```yaml
volumes:
  - ./backend:/app  # Montaje bind
```

Esto mapea tu carpeta local `backend/` dentro del contenedor.

**Experimento**:
```bash
# Iniciar la aplicación
docker compose up -d

# Edita backend/app/routes.py — cambia la respuesta de health:
# return {"status": "healthy", "version": "2.0", "database": "mysql", "framework": "fastapi"}

# Uvicorn detecta el cambio automáticamente (--reload)
# Verifica http://localhost:5000/api/health
```

**Pregunta**: ¿Por qué esto es útil para desarrollo pero no para producción?

### 5.2 — Respaldo de la Base de Datos

Como la base de datos es externa (en tu host), puedes hacer respaldo directamente:

```bash
# Respaldo con mysqldump
mysqldump -u root -p ecommerce_practica > backup.sql

# Verificar el respaldo
head -50 backup.sql

# Restaurar
mysql -u root -p ecommerce_practica < backup.sql
```

### 5.3 — Volúmenes de Solo Lectura

```bash
# Puedes montar volúmenes como solo lectura por seguridad
docker run --rm -v $(pwd)/backend:/app:ro python:3.12-slim ls /app
```

**Pregunta**: ¿Cuándo usarías un montaje de solo lectura?

### 5.4 — Datos Efímeros del Contenedor

```bash
# Crear un archivo dentro del contenedor
docker compose exec backend bash -c "echo 'datos temporales' > /tmp/test.txt && cat /tmp/test.txt"

# Reiniciar el contenedor
docker compose restart backend

# Intentar leer el archivo
docker compose exec backend bash -c "cat /tmp/test.txt" 2>&1 || echo "¡El archivo se perdió!"
```

**Pregunta**: ¿Por qué se perdió el archivo? ¿Cómo lo preservarías?

---

## Comparación de Tipos de Volumen

| Tipo | Sintaxis | Gestionado por | Persiste | Caso de uso |
|------|----------|---------------|----------|-------------|
| Volumen nombrado | `datos:/var/lib/...` | Docker | Sí | Almacenamiento de BD |
| Montaje bind | `./codigo:/app` | Tú | Sí | Recarga en desarrollo |
| tmpfs | `tmpfs: /tmp` | Kernel | No | Datos temporales sensibles |

---

## Verificación
Deberías poder:
- [ ] Explicar la diferencia entre volúmenes y montajes bind
- [ ] Usar montajes bind para flujos de desarrollo
- [ ] Hacer respaldo y restaurar datos de MySQL
- [ ] Entender cuándo los datos persisten vs. cuándo se pierden
