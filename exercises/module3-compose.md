# Módulo 3: Aplicaciones Multi-Contenedor con Docker Compose

## Objetivo
Usar Docker Compose para orquestar la aplicación e-commerce (frontend + backend + base de datos externa MySQL).

---

## Conceptos

- **Docker Compose**: Herramienta para definir y ejecutar aplicaciones multi-contenedor
- **Servicios**: Cada contenedor en el archivo compose
- **depends_on**: Define el orden de inicio entre servicios
- **extra_hosts**: Permite que los contenedores accedan al host (para la BD externa)

---

## Ejercicios

### 3.1 — Examinar docker-compose.yml

Abre `docker-compose.yml` en la raíz del proyecto. Identifica:

1. ¿Cuántos servicios están definidos?
2. ¿Cómo se conecta el backend a la base de datos externa?
3. ¿Qué hace `extra_hosts` con `host.docker.internal`?
4. ¿Qué puertos están expuestos al host?

### 3.2 — Iniciar la Aplicación Completa

```bash
# Desde la raíz del proyecto
cp .env.example .env
# Edita .env con tus credenciales reales de MySQL

# Construir e iniciar todos los servicios
docker compose up --build
```

Observa los logs. Verás el backend conectándose a la base de datos.
Abre http://localhost en tu navegador — ¡el dashboard del e-commerce debería funcionar!

### 3.3 — Probar la Aplicación

1. Navega el Dashboard — revisa estadísticas (productos, clientes, pedidos, ingresos)
2. Ve a Productos — filtra por marca, busca por nombre
3. Revisa Pedidos — ve los pedidos con badges de estado
4. Navega Clientes, Facturas y Pagos

### 3.4 — Explorar los Servicios en Ejecución

```bash
# En otra terminal
docker compose ps

# Ver logs de un servicio específico
docker compose logs backend

# Conectar a MySQL directamente (en tu host)
mysql -u root -p ecommerce_practica -e "SHOW TABLES;"
```

### 3.5 — Consultar la Base de Datos

```bash
# Conectar a MySQL en tu host
mysql -u root -p ecommerce_practica

# Dentro de MySQL:
SELECT COUNT(*) FROM Productos;
SELECT nombre, precio, stock FROM Productos WHERE stock < 15;
SELECT c.nombre, COUNT(p.id_pedido) as total_pedidos
  FROM Clientes c JOIN Pedidos p ON c.id_cliente = p.id_cliente
  GROUP BY c.nombre ORDER BY total_pedidos DESC LIMIT 5;
EXIT;
```

### 3.6 — Gestión de Servicios

```bash
# Detener todos los servicios
docker compose stop

# Iniciarlos de nuevo (sin reconstruir)
docker compose start

# Reiniciar solo el backend
docker compose restart backend

# Destruir todo (detiene y elimina contenedores)
docker compose down
```

---

## Anatomía de docker-compose.yml

```yaml
services:        # Define tus contenedores
  nombre_servicio:
    image:       # Usar una imagen pre-construida
    build:       # O construir desde un Dockerfile
    ports:       # Mapear puertos host:contenedor
    environment: # Establecer variables de entorno
    volumes:     # Montar archivos/directorios
    depends_on:  # Dependencias de inicio
    extra_hosts: # Mapeo de hosts adicionales
```

---

## Verificación
Deberías poder:
- [ ] Escribir un docker-compose.yml desde cero
- [ ] Iniciar, detener y gestionar aplicaciones multi-contenedor
- [ ] Ver logs de servicios individuales
- [ ] Conectar a MySQL desde el host
- [ ] Entender las dependencias entre servicios
