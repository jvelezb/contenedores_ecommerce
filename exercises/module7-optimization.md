# Module 7: Multi-Stage Builds and Optimization

## Objective
Optimize Docker images for production using multi-stage builds, security practices, and size reduction.

---

## Concepts

- **Multi-stage builds**: Use multiple FROM statements to separate build and runtime
- **Layer optimization**: Minimize layers and leverage caching
- **Non-root user**: Run containers as unprivileged users
- **Image size**: Smaller images = faster deploys, less attack surface

---

## Exercises

### 7.1 — Compare Development vs Production Dockerfiles

Open both files side by side:
- `backend/Dockerfile` (development)
- `backend/Dockerfile.prod` (production)

**Questions**:
1. How many stages does the production Dockerfile have?
2. Why do we install dependencies in a separate stage?
3. What is the `--prefix=/install` flag doing?
4. Why do we create a non-root user?
5. What's the difference between `--reload` (dev) and `--workers 4` (prod)?

### 7.2 — Build and Compare Image Sizes

```bash
cd backend

# Build development image
docker build -t ecom-backend:dev .

# Build production image
docker build -t ecom-backend:prod -f Dockerfile.prod .

# Compare sizes
docker images | grep ecom-backend
```

**Question**: What is the size difference? Why?

### 7.3 — Verify Non-Root User

```bash
# Check who runs in the dev image
docker run --rm ecom-backend:dev whoami

# Check who runs in the prod image
docker run --rm ecom-backend:prod whoami
```

**Question**: Why is running as non-root important for security?

### 7.4 — Inspect Image Layers

```bash
# See all layers in each image
docker history ecom-backend:dev
docker history ecom-backend:prod
```

**Question**: Which image has fewer layers? Why does that matter?

### 7.5 — Run the Production Stack

```bash
cd ..  # Back to project root

# Use the production compose file
docker compose -f docker-compose.prod.yml up --build -d

# Verify it works
curl http://localhost/api/health
```

### 7.6 — Optimization Techniques Summary

Try these optimizations on the development Dockerfile:

1. **Combine RUN commands** to reduce layers:
```dockerfile
# Before (2 layers)
RUN apt-get update
RUN apt-get install -y curl

# After (1 layer)
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
```

2. **Order instructions by change frequency**:
   - Least changing (base image, system deps) at the top
   - Most changing (application code) at the bottom

3. **Use specific image tags** (not `latest`):
```dockerfile
# Bad
FROM python:latest

# Good
FROM python:3.12-slim
```

### 7.7 — Security Scan (Bonus)

```bash
# Use Docker Scout to scan for vulnerabilities
docker scout cves task-backend:prod
```

---

## Optimization Checklist

- [ ] Use slim/alpine base images
- [ ] Multi-stage builds to separate build and runtime
- [ ] Copy dependency files before source code (layer caching)
- [ ] Use `--no-cache-dir` with pip
- [ ] Run as non-root user
- [ ] Use `.dockerignore` to exclude unnecessary files
- [ ] Pin specific image versions
- [ ] Minimize the number of layers

---

## Checkpoint
You should be able to:
- [ ] Write a multi-stage Dockerfile
- [ ] Reduce image size significantly
- [ ] Run containers as non-root users
- [ ] Explain layer caching optimization
- [ ] Compare dev vs prod Docker configurations
