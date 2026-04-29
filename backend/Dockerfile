# ============================================
# MÓDULO 2: Dockerfile básico
# ============================================
# Este Dockerfile construye el backend FastAPI.
# Los estudiantes aprenderán cada instrucción paso a paso.

# Paso 1: Elegir una imagen base
# Usamos python:3.12-slim para un tamaño más reducido
FROM python:3.12-slim

# Paso 2: Establecer el directorio de trabajo dentro del contenedor
WORKDIR /app

# Paso 3: Copiar el archivo de dependencias primero (optimización de caché de capas)
COPY requirements.txt .

# Paso 4: Instalar las dependencias de Python
RUN pip install --no-cache-dir -r requirements.txt

# Paso 5: Copiar el resto del código de la aplicación
COPY . .

# Paso 6: Exponer el puerto en el que corre la aplicación
EXPOSE 5000

# Paso 7: Definir el comando para ejecutar la aplicación
# Desarrollo: Uvicorn con --reload para recarga automática
# Producción: Uvicorn con múltiples workers (ver Dockerfile.prod)
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "5000", "--reload"]
