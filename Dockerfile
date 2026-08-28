# Imagen base ligera de Python
FROM python:3.11-slim

# Evitar que Python genere archivos .pyc y activar logs en tiempo real
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Directorio de trabajo en el contenedor
WORKDIR /app

# Copiar requerimientos e instalarlos
COPY backend/requirements.txt /app/backend/requirements.txt
RUN pip install --no-cache-dir -r /app/backend/requirements.txt

# Copiar el backend y el frontend compilado (web)
COPY backend/ /app/backend/
COPY frontend/build/web/ /app/frontend/build/web/

# Exponer el puerto del servidor Flask
EXPOSE 5000

# Comando para iniciar la aplicación
CMD ["python", "backend/motor.py"]
