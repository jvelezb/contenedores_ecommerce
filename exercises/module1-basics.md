# Módulo 1: Conceptos Básicos de Docker

## Objetivo
Entender qué es Docker, cómo funcionan las imágenes y contenedores, y ejecutar tu primer contenedor.

---

## Conceptos

- **Imagen**: Una plantilla de solo lectura con instrucciones para crear un contenedor (como una clase)
- **Contenedor**: Una instancia en ejecución de una imagen (como un objeto)
- **Docker Hub**: Registro público de imágenes Docker
- **Dockerfile**: Un archivo de texto con instrucciones para construir una imagen

---

## Ejercicios

### 1.1 — Verificar la Instalación de Docker

```bash
docker --version
docker compose version
```

### 1.2 — Ejecutar tu Primer Contenedor

```bash
# Descargar y ejecutar la imagen hello-world
docker run hello-world
```

**Pregunta**: ¿Qué pasó? Traza los pasos que Docker realizó.

### 1.3 — Ejecutar un Contenedor Interactivo

```bash
# Ejecutar Ubuntu y obtener una terminal dentro
docker run -it ubuntu:22.04 bash

# Dentro del contenedor, prueba:
cat /etc/os-release
whoami
ls /
exit
```

**Pregunta**: ¿Es el mismo sistema operativo que tu máquina host? ¿Por qué sí o por qué no?

### 1.4 — Explorar el Ciclo de Vida de un Contenedor

```bash
# Ejecutar un contenedor en segundo plano
docker run -d --name mi-nginx nginx:latest

# Listar contenedores en ejecución
docker ps

# Ver los logs
docker logs mi-nginx

# Detener el contenedor
docker stop mi-nginx

# Listar todos los contenedores (incluyendo detenidos)
docker ps -a

# Eliminar el contenedor
docker rm mi-nginx
```

### 1.5 — Explorar Imágenes

```bash
# Listar imágenes locales
docker images

# Descargar una imagen específica
docker pull python:3.12-slim

# Inspeccionar una imagen
docker inspect python:3.12-slim

# Verificar el tamaño de la imagen
docker images python
```

**Pregunta**: ¿Cuál es la diferencia de tamaño entre `python:3.12` y `python:3.12-slim`?

### 1.6 — Mapeo de Puertos

```bash
# Ejecutar nginx y mapear el puerto 8080 del host al puerto 80 del contenedor
docker run -d -p 8080:80 --name web nginx:latest

# Abrir http://localhost:8080 en tu navegador
# Luego limpiar
docker stop web && docker rm web
```

---

## Resumen de Comandos Clave

| Comando | Descripción |
|---------|-------------|
| `docker run` | Crear e iniciar un contenedor |
| `docker ps` | Listar contenedores en ejecución |
| `docker ps -a` | Listar todos los contenedores |
| `docker images` | Listar imágenes locales |
| `docker stop` | Detener un contenedor en ejecución |
| `docker rm` | Eliminar un contenedor |
| `docker logs` | Ver los logs de un contenedor |
| `docker inspect` | Información detallada de un contenedor/imagen |

---

## Verificación
Deberías poder:
- [ ] Ejecutar contenedores desde imágenes de Docker Hub
- [ ] Mapear puertos entre el host y el contenedor
- [ ] Iniciar, detener y eliminar contenedores
- [ ] Entender la diferencia entre imágenes y contenedores
