import os

# URL de conexión a la base de datos MySQL
# Se lee de la variable de entorno DATABASE_URL o usa el valor por defecto
DATABASE_URL = os.environ.get(
    "DATABASE_URL",
    "mysql+pymysql://root:password@db:3306/ecommerce_practica?charset=utf8mb4",
)
