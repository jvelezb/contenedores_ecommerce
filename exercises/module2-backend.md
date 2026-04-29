# Module 2: Building the Backend Container

## Objective
Write a Dockerfile for the Python FastAPI backend and understand each instruction.

---

## Concepts

- **FROM**: Sets the base image
- **WORKDIR**: Sets the working directory inside the container
- **COPY**: Copies files from host to container
- **RUN**: Executes a command during build
- **EXPOSE**: Documents which port the container listens on
- **CMD**: Default command when the container starts

---

## Exercises

### 2.1 — Examine the Dockerfile

Open `backend/Dockerfile` and read each comment. Answer:

1. Why do we use `python:3.12-slim` instead of `python:3.12`?
2. Why do we copy `requirements.txt` before copying the rest of the code?
3. What does `--no-cache-dir` do in the pip install command?
4. What does `--reload` do in the Uvicorn command?

### 2.2 — Build the Image

```bash
cd backend

# Build the image and tag it
docker build -t ecom-backend:v1 .

# List images to see it
docker images | grep ecom-backend
```

**Question**: How large is the image? Note this for comparison in Module 7.

### 2.3 — Run the Backend (It Will Fail!)

```bash
docker run -p 5000:5000 ecom-backend:v1
```

**Question**: Why does it fail? (Hint: it needs a database)

### 2.4 — Run with Environment Variable Override

```bash
# For now, let's just verify the container starts
# We'll use SQLite temporarily
docker run -p 5000:5000 \
  -e DATABASE_URL=sqlite:///tmp/test.db \
  ecom-backend:v1
```

Open http://localhost:5000/api/health — you should see `{"status":"healthy","database":"mysql","framework":"fastapi"}`

FastAPI also auto-generates interactive API docs:
- Swagger UI: http://localhost:5000/docs
- ReDoc: http://localhost:5000/redoc

### 2.5 — Explore the Running Container

```bash
# In another terminal, find the container
docker ps

# Get a shell inside the running container
docker exec -it <container_id> bash

# Inside the container:
ls /app
pip list
python --version
cat /etc/os-release
exit
```

### 2.6 — Layer Caching Experiment

```bash
# Modify app/routes.py (add a comment)
# Rebuild the image
docker build -t ecom-backend:v2 .
```

**Question**: Which steps were cached? Which were re-executed?
Now try modifying `requirements.txt` and rebuild. What happens?

### 2.7 — The .dockerignore File

Open `backend/.dockerignore`. 

**Question**: Why do we exclude `__pycache__`, `.git`, and `.venv`?

---

## Key Dockerfile Instructions

| Instruction | Purpose |
|-------------|---------|
| `FROM` | Base image |
| `WORKDIR` | Set working directory |
| `COPY` | Copy files into image |
| `RUN` | Execute build command |
| `EXPOSE` | Document port |
| `CMD` | Default run command |
| `ENV` | Set environment variable |
| `ARG` | Build-time variable |

---

## Checkpoint
You should be able to:
- [ ] Write a Dockerfile from scratch
- [ ] Build and tag an image
- [ ] Understand layer caching
- [ ] Use `docker exec` to inspect a running container
- [ ] Explain each Dockerfile instruction
