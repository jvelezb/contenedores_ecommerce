# Module 5: Volumes and Data Persistence

## Objective
Understand how Docker handles data persistence using volumes and bind mounts.

---

## Concepts

- **Volumes**: Docker-managed storage, persists beyond container lifecycle
- **Bind mounts**: Maps a host directory into the container
- **tmpfs**: In-memory storage (Linux only), lost when container stops
- **Named volumes**: Volumes with a specific name for easy reference
- **Init scripts**: MySQL runs `.sql` files from `/docker-entrypoint-initdb.d/` only on first init

---

## Exercises

### 5.1 — The Problem: Data Loss Without Volumes

```bash
# Start the app — MySQL will initialize the schema
docker compose up -d
# (Browse http://localhost — check the data)

# Now destroy everything
docker compose down

# Start again
docker compose up -d
# (Check http://localhost)
```

**Question**: Are your products and orders still there? Why?

Now try:
```bash
# Destroy everything INCLUDING volumes
docker compose down -v

# Start again
docker compose up -d
```

**Question**: What happened? MySQL re-ran the init script. Why?

### 5.2 — Inspect the Named Volume

```bash
docker volume ls
docker volume inspect docker-workshop_mysqldata
```

**Question**: Where is the MySQL data physically stored on your host?

### 5.3 — Understand the Init Script Mount

Look at the `db` service in `docker-compose.yml`:

```yaml
volumes:
  - mysqldata:/var/lib/mysql
  - ./database/ecommerce_practica.sql:/docker-entrypoint-initdb.d/01-schema.sql
```

- The first volume persists MySQL data across restarts
- The second is a bind mount that copies the SQL schema into MySQL's init directory

**Question**: When does MySQL execute the init script? (Hint: only when `/var/lib/mysql` is empty)

### 5.4 — Bind Mounts for Development

Look at the backend service:

```yaml
volumes:
  - ./backend:/app  # Bind mount
```

**Experiment**:
```bash
docker compose up -d

# Edit backend/app/routes.py — change the health response:
# return jsonify({"status": "healthy", "version": "2.0", "database": "mysql"})

# Restart backend to pick up changes
docker compose restart backend

# Check http://localhost:5000/api/health
```

**Question**: Why is this useful for development but not for production?

### 5.5 — Volume Backup and Restore

```bash
# Backup the MySQL volume to a tar file
docker run --rm \
  -v docker-workshop_mysqldata:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/db-backup.tar.gz -C /data .

# Verify the backup
ls -lh db-backup.tar.gz

# Destroy the volume
docker compose down -v

# Recreate and restore
docker volume create docker-workshop_mysqldata
docker run --rm \
  -v docker-workshop_mysqldata:/data \
  -v $(pwd):/backup \
  alpine sh -c "rm -rf /data/* && tar xzf /backup/db-backup.tar.gz -C /data"

docker compose up -d
```

### 5.6 — MySQL Dump (Alternative Backup)

```bash
# Use mysqldump for a logical backup
docker compose exec db mysqldump -u ecomuser -pecompass ecommerce_practica > backup.sql

# Check the dump
head -50 backup.sql
```

---

## Volume Types Comparison

| Type | Syntax | Managed by | Persists | Use Case |
|------|--------|-----------|----------|----------|
| Named volume | `mysqldata:/var/lib/mysql` | Docker | Yes | Database storage |
| Bind mount | `./code:/app` | You | Yes | Development hot-reload |
| Bind mount | `./schema.sql:/docker-entrypoint-initdb.d/` | You | Yes | DB initialization |
| tmpfs | `tmpfs: /tmp` | Kernel | No | Sensitive temp data |

---

## Checkpoint
You should be able to:
- [ ] Explain the difference between volumes and bind mounts
- [ ] Create and inspect named volumes
- [ ] Backup and restore volume data (tar and mysqldump)
- [ ] Use bind mounts for development workflows
- [ ] Understand MySQL init script behavior
- [ ] Understand when data persists vs. when it's lost
