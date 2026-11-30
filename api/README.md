# Agenda API · FastAPI + Neon PostgreSQL

API REST de la Fase 2 (`v0.2.0`) para el Gestor de Agenda. Expone documentación Swagger automática en `/docs`.

## Requisitos

- Python 3.11+ (probado en Python 3.13)
- Base de datos Neon PostgreSQL con `database/schema.sql` ejecutado.

## Instalación local

```powershell
cd api
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

## Variables de entorno

Copia `.env.example` a `.env` y asigna tu cadena de conexión de Neon:

```powershell
Copy-Item .env.example .env
```

> `.env` está ignorado por `api/.gitignore`. Nunca subas `DATABASE_URL` al repositorio.

## Ejecución local

```powershell
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Swagger UI disponible en `http://localhost:8000/docs`.

Para probar el cliente Flutter contra esta API local:

```powershell
# Android Emulator
flutter run --dart-define=API_URL=http://10.0.2.2:8000

# Flutter Web / Windows
flutter run -d chrome --dart-define=API_URL=http://localhost:8000

# Script de verificación real (desde la raíz del repositorio)
dart run tool/prueba_neon.dart
```

## Despliegue en Render

- **Root Directory:** `api`
- **Build Command:** `pip install -r requirements.txt`
- **Start Command:** `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
- **Environment Variable:** `DATABASE_URL` con la cadena de Neon (`sslmode=require`).
