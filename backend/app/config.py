import os

# URL de conexión a la base de datos MySQL externa
# host.docker.internal permite que los contenedores accedan al localhost del host
DATABASE_URL = os.environ.get(
    "DATABASE_URL",
    "mysql+pymysql://root:TuPasswordSeguro123@host.docker.internal:3306/ecommerce_practica?charset=utf8mb4",
)
