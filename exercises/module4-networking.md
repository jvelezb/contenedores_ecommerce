# Módulo 4: Redes en Docker

## Objetivo
Entender cómo los contenedores se comunican entre sí y con el mundo exterior.

---

## Conceptos

- **Red bridge**: Red por defecto; los contenedores pueden comunicarse por nombre
- **Red host**: El contenedor comparte la pila de red del host
- **Resolución DNS**: Docker Compose crea una entrada DNS para cada nombre de servicio
- **Proxy reverso**: Nginx reenvía las peticiones `/api` al backend
- **host.docker.internal**: Nombre especial que resuelve a la IP del host

---

## Ejercicios

### 4.1 — Inspeccionar la Red por Defecto

```bash
# Iniciar la aplicación
docker compose up -d

# Listar redes
docker network ls

# Encontrar la red de compose (normalmente <proyecto>_default)
docker network inspect docker-workshop_default
```

**Pregunta**: ¿Qué contenedores están conectados a esta red? ¿Qué IPs tienen?

### 4.2 — Probar Comunicación entre Contenedores

```bash
# Obtener una terminal en el contenedor backend
docker compose exec backend bash

# Dentro del contenedor, intenta resolver el frontend
python -c "import socket; print(socket.gethostbyname('frontend'))"

# Intenta resolver host.docker.internal (tu máquina host)
python -c "import socket; print(socket.gethostbyname('host.docker.internal'))"

exit
```

**Pregunta**: ¿Cómo resuelve el backend `host.docker.internal` a una IP?

### 4.3 — Probar Conectividad con MySQL Externo

```bash
# Desde el contenedor backend, conectar a MySQL en el host
docker compose exec backend python -c "
import pymysql
conn = pymysql.connect(host='host.docker.internal', user='root', password='TuPassword', database='ecommerce_practica')
cursor = conn.cursor()
cursor.execute('SELECT COUNT(*) FROM Productos')
print(f'Productos en BD: {cursor.fetchone()[0]}')
conn.close()
"
```

### 4.4 — Entender el Proxy Reverso de Nginx

Abre `frontend/nginx.conf`:

```nginx
location /api/ {
    proxy_pass http://backend:5000/api/;
}
```

**Preguntas**:
- ¿Por qué Nginx usa `backend` como nombre de host?
- ¿Por qué no exponemos el puerto 5000 al público en producción?
- ¿Cuál es el beneficio del patrón de proxy reverso?

### 4.5 — Probar Aislamiento de Red

```bash
# Crear una red personalizada
docker network create red-aislada

# Ejecutar un contenedor en la red aislada
docker run -d --name aislado --network red-aislada nginx:latest

# Intentar alcanzarlo desde la red de compose
docker compose exec backend bash -c "python -c \"import socket; socket.gethostbyname('aislado')\"" 2>&1 || echo "¡No se puede alcanzar!"
```

**Pregunta**: ¿Por qué el backend no puede alcanzar el contenedor aislado?

```bash
# Limpiar
docker stop aislado && docker rm aislado
docker network rm red-aislada
```

### 4.6 — Expose vs Ports

En `docker-compose.yml`, cambia el backend para usar `expose` en vez de `ports`:

```yaml
backend:
  # ports:
  #   - "5000:5000"
  expose:
    - "5000"
```

**Pregunta**: ¿Puedes acceder a http://localhost:5000 desde tu navegador?
¿El contenedor frontend aún puede alcanzar el backend? ¿Por qué?

(Revierte el cambio después de probar)

---

## Resumen de Tipos de Red

| Tipo | Caso de uso | Contenedor a Contenedor | Acceso del Host |
|------|-------------|------------------------|-----------------|
| bridge | Por defecto, la mayoría de apps | Por nombre de servicio | Vía mapeo de puertos |
| host | Rendimiento crítico | Vía localhost | Directo |
| none | Aislamiento de seguridad | Sin red | No |

---

## Verificación
Deberías poder:
- [ ] Explicar cómo funciona la resolución DNS de Docker
- [ ] Inspeccionar redes de Docker
- [ ] Entender la diferencia entre `ports` y `expose`
- [ ] Explicar el patrón de proxy reverso
- [ ] Probar conectividad entre contenedores
