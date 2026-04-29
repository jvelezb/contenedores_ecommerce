# Module 6: Environment Variables and Configuration

## Objective
Learn how to configure containers using environment variables and .env files.

---

## Concepts

- **Environment variables**: Key-value pairs passed to containers at runtime
- **.env file**: File containing environment variables, loaded by Docker Compose
- **Variable substitution**: Using `${VAR:-default}` syntax in compose files
- **Secrets management**: Keeping sensitive data out of images

---

## Exercises

### 6.1 — Examine Current Configuration

Trace how environment variables flow through the application:

1. `.env.example` defines the variables (`MYSQL_USER`, `MYSQL_PASSWORD`, etc.)
2. `docker-compose.yml` references them with `${VAR:-default}` syntax
3. MySQL uses `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD` to create the DB
4. `backend/app/config.py` reads `DATABASE_URL` with `os.environ.get()`

**Question**: Trace the `DATABASE_URL` from `.env` → `docker-compose.yml` → Python code.

### 6.2 — Change Database Credentials

```bash
# Edit .env
MYSQL_ROOT_PASSWORD=newrootpass
MYSQL_DATABASE=ecommerce_practica
MYSQL_USER=student
MYSQL_PASSWORD=securepass123

# Recreate the services (need -v to reinitialize MySQL with new credentials)
docker compose down -v
docker compose up --build -d
```

Verify the backend connects with the new credentials.

### 6.3 — Override Variables at Runtime

```bash
# Override a single variable
MYSQL_PASSWORD=override123 docker compose up -d
```

### 6.4 — Inspect Environment Inside a Container

```bash
docker compose exec backend env | sort
docker compose exec db env | grep MYSQL
```

### 6.5 — Security: What NOT to Do

```dockerfile
# BAD: Never put secrets in the Dockerfile!
# ENV MYSQL_PASSWORD=mysecretpassword

# BAD: Never put secrets in the image layers!
# COPY .env /app/.env
```

**Question**: Why are these dangerous?

```bash
# Anyone can see image layers
docker history ecom-backend:v1
```

### 6.6 — Multiple Environment Files

Create a `docker-compose.override.yml` for local development:

```yaml
# docker-compose.override.yml
services:
  backend:
    environment:
      FLASK_DEBUG: "1"
      FLASK_ENV: development
```

```bash
# Docker Compose automatically merges override files
docker compose up -d
docker compose exec backend env | grep FLASK
```

---

## Best Practices

| Do | Don't |
|----|-------|
| Use `.env` files for local dev | Commit `.env` to git |
| Use `${VAR:-default}` for defaults | Hardcode secrets in Dockerfiles |
| Pass secrets at runtime | Bake secrets into images |
| Use different `.env` per environment | Share production credentials |

---

## Checkpoint
You should be able to:
- [ ] Configure containers with environment variables
- [ ] Use .env files with Docker Compose
- [ ] Override variables at runtime
- [ ] Explain why secrets should never be in Docker images
- [ ] Understand how MySQL uses env vars for initialization
