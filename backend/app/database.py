from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, sessionmaker

from app.config import DATABASE_URL

# Motor de conexión a MySQL con verificación de conexión activa
engine = create_engine(DATABASE_URL, pool_pre_ping=True)

# Fábrica de sesiones para interactuar con la base de datos
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


class Base(DeclarativeBase):
    """Clase base para todos los modelos de SQLAlchemy."""
    pass


def get_db():
    """Dependencia de FastAPI que provee una sesión de base de datos.
    Se cierra automáticamente al finalizar la petición."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
