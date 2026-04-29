# Module 4: Docker Networking

## Objective
Understand how containers communicate with each other and the outside world.

---

## Concepts

- **Bridge network**: Default network; containers can communicate by name
- **Host network**: Container shares the host's network stack
- **DNS resolution**: Docker Compose creates a DNS entry for each service name
- **Reverse proxy**: Nginx forwards `/api` requests to the backend

---

## Exercises

### 4.1 — Inspect the Default Network

```bash
# Start the app
docker compose up -d

# List networks
docker network ls

# Find the compose network (usually <project>_default)
docker network inspect docker-workshop_default
```

**Question**: Which containers are connected to this network? What IPs do they have?

### 4.2 — Test Container-to-Container Communication

```bash
# Get a shell in the backend container
docker compose exec backend bash

# Inside the container, try reaching the database by service name
python -c "import socket; print(socket.gethostbyname('db'))"

# Try reaching the frontend
python -c "import socket; print(socket.gethostbyname('frontend'))"

exit
```

**Question**: How does the backend resolve `db` to an IP address?

### 4.3 — Test MySQL Connectivity Between Containers

```bash
# From the backend container, connect to MySQL
docker compose exec backend python -c "
import pymysql
conn = pymysql.connect(host='db', user='ecomuser', password='ecompass', database='ecommerce_practica')
cursor = conn.cursor()
cursor.execute('SELECT COUNT(*) FROM Productos')
print(f'Products in DB: {cursor.fetchone()[0]}')
conn.close()
"
```

### 4.4 — Understand the Nginx Reverse Proxy

Open `frontend/nginx.conf`:

```nginx
location /api/ {
    proxy_pass http://backend:5000/api/;
}
```

**Questions**: 
- Why does Nginx use `backend` as the hostname?
- Why don't we expose port 5000 to the public in production?
- What is the benefit of this reverse proxy pattern?

### 4.5 — Test Network Isolation

```bash
# Create a custom network
docker network create isolated-net

# Run a container on the isolated network
docker run -d --name isolated --network isolated-net nginx:latest

# Try to reach it from the compose network
docker compose exec backend bash -c "python -c \"import socket; socket.gethostbyname('isolated')\"" 2>&1 || echo "Cannot reach!"
```

**Question**: Why can't the backend reach the isolated container?

```bash
# Clean up
docker stop isolated && docker rm isolated
docker network rm isolated-net
```

### 4.6 — Expose vs Ports

In `docker-compose.yml`, change the backend to use `expose` instead of `ports`:

```yaml
backend:
  # ports:
  #   - "5000:5000"
  expose:
    - "5000"
```

**Question**: Can you still access http://localhost:5000 from your browser? 
Can the frontend container still reach the backend? Why?

(Revert the change after testing)

---

## Network Types Summary

| Type | Use Case | Container-to-Container | Host Access |
|------|----------|----------------------|-------------|
| bridge | Default, most apps | By service name | Via port mapping |
| host | Performance-critical | Via localhost | Direct |
| none | Security isolation | No networking | No |

---

## Checkpoint
You should be able to:
- [ ] Explain how Docker DNS resolution works
- [ ] Inspect Docker networks
- [ ] Understand the difference between `ports` and `expose`
- [ ] Explain the reverse proxy pattern
- [ ] Test connectivity between containers
