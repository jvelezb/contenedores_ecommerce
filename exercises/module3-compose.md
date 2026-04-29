# Module 3: Multi-Container Apps with Docker Compose

## Objective
Use Docker Compose to orchestrate the 3-tier e-commerce application (frontend + backend + MySQL database).

---

## Concepts

- **Docker Compose**: Tool for defining and running multi-container applications
- **Services**: Each container in the compose file
- **depends_on**: Defines startup order between services
- **Healthcheck**: Verifies a service is ready before dependents start
- **Init scripts**: MySQL auto-executes `.sql` files in `/docker-entrypoint-initdb.d/`

---

## Exercises

### 3.1 — Examine docker-compose.yml

Open `docker-compose.yml` in the project root. Identify:

1. How many services are defined?
2. What image does the database use?
3. How does the backend know to wait for the database?
4. How is the SQL schema loaded into MySQL automatically?
5. What ports are exposed to the host?

### 3.2 — Start the Full Application

```bash
# From the project root
cp .env.example .env

# Build and start all services
docker compose up --build
```

Watch the logs. You'll see MySQL initializing the schema, then the backend connecting.
Open http://localhost in your browser — the e-commerce dashboard should be working!

### 3.3 — Test the Application

1. Browse the Dashboard — check stats (products, customers, orders, revenue)
2. Go to Productos — filter by brand, search by name
3. Check Pedidos — see orders with status badges
4. Browse Clientes, Facturas, and Pagos

### 3.4 — Explore Running Services

```bash
# In another terminal
docker compose ps

# View logs for a specific service
docker compose logs backend
docker compose logs db

# Connect to MySQL directly
docker compose exec db mysql -u ecomuser -pecompass ecommerce_practica -e "SHOW TABLES;"
```

### 3.5 — Query the Database

```bash
# Get a MySQL shell
docker compose exec db mysql -u ecomuser -pecompass ecommerce_practica

# Inside MySQL:
SELECT COUNT(*) FROM Productos;
SELECT nombre, precio, stock FROM Productos WHERE stock < 15;
SELECT c.nombre, COUNT(p.id_pedido) as total_pedidos
  FROM Clientes c JOIN Pedidos p ON c.id_cliente = p.id_cliente
  GROUP BY c.nombre ORDER BY total_pedidos DESC LIMIT 5;
EXIT;
```

### 3.6 — Service Management

```bash
# Stop all services
docker compose stop

# Start them again (without rebuilding)
docker compose start

# Restart just the backend
docker compose restart backend

# Tear everything down (stops and removes containers)
docker compose down
```

---

## docker-compose.yml Anatomy

```yaml
services:        # Define your containers
  service_name:
    image:       # Use a pre-built image
    build:       # Or build from a Dockerfile
    ports:       # Map host:container ports
    environment: # Set environment variables
    volumes:     # Mount files/directories
    depends_on:  # Startup dependencies
    healthcheck: # Health verification

volumes:         # Named volumes for persistence
```

---

## Checkpoint
You should be able to:
- [ ] Write a docker-compose.yml from scratch
- [ ] Start, stop, and manage multi-container apps
- [ ] View logs for individual services
- [ ] Connect to MySQL inside a container
- [ ] Understand service dependencies and health checks
- [ ] Understand how init scripts populate the database
