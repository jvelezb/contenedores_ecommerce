# Module 1: Docker Basics

## Objective
Understand what Docker is, how images and containers work, and run your first container.

---

## Concepts

- **Image**: A read-only template with instructions for creating a container (like a class)
- **Container**: A running instance of an image (like an object)
- **Docker Hub**: Public registry of Docker images
- **Dockerfile**: A text file with instructions to build an image

---

## Exercises

### 1.1 — Verify Docker Installation

```bash
docker --version
docker compose version
```

### 1.2 — Run Your First Container

```bash
# Pull and run the hello-world image
docker run hello-world
```

**Question**: What happened? Trace the steps Docker took.

### 1.3 — Run an Interactive Container

```bash
# Run Ubuntu and get a shell inside it
docker run -it ubuntu:22.04 bash

# Inside the container, try:
cat /etc/os-release
whoami
ls /
exit
```

**Question**: Is this the same OS as your host machine? Why or why not?

### 1.4 — Explore Container Lifecycle

```bash
# Run a container in the background
docker run -d --name my-nginx nginx:latest

# List running containers
docker ps

# View logs
docker logs my-nginx

# Stop the container
docker stop my-nginx

# List all containers (including stopped)
docker ps -a

# Remove the container
docker rm my-nginx
```

### 1.5 — Explore Images

```bash
# List local images
docker images

# Pull a specific image
docker pull python:3.12-slim

# Inspect an image
docker inspect python:3.12-slim

# Check image size
docker images python
```

**Question**: What is the size difference between `python:3.12` and `python:3.12-slim`?

### 1.6 — Port Mapping

```bash
# Run nginx and map port 8080 on host to port 80 in container
docker run -d -p 8080:80 --name web nginx:latest

# Open http://localhost:8080 in your browser
# Then clean up
docker stop web && docker rm web
```

---

## Key Commands Summary

| Command | Description |
|---------|-------------|
| `docker run` | Create and start a container |
| `docker ps` | List running containers |
| `docker ps -a` | List all containers |
| `docker images` | List local images |
| `docker stop` | Stop a running container |
| `docker rm` | Remove a container |
| `docker logs` | View container logs |
| `docker inspect` | Detailed info about a container/image |

---

## Checkpoint
You should be able to:
- [ ] Run containers from Docker Hub images
- [ ] Map ports between host and container
- [ ] Start, stop, and remove containers
- [ ] Understand the difference between images and containers
