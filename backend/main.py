# Punto de entrada de la aplicación FastAPI
# Uvicorn usa este archivo: uvicorn main:app
from app import create_app

app = create_app()
