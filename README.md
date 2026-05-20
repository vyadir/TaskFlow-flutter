# TaskFlow — Flutter Web

Versión Flutter Web del proyecto TaskFlow: tablero de gestión de tareas con backend Express.js y base de datos PostgreSQL.

## Stack

| Capa | Tecnología |
|------|-----------|
| Frontend | Flutter Web 3.x |
| Estado | Provider |
| Backend | Express.js (Node 20) |
| Base de datos | PostgreSQL 16 |
| Servidor web | nginx (sirve Flutter + proxy API) |
| Contenedores | Docker + Docker Compose |

## Requisitos

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)

No necesitas Flutter, Node.js ni PostgreSQL instalados localmente.

## Correr el proyecto

```bash
docker-compose up --build
```

La primera vez tarda unos minutos (descarga la imagen de Flutter para compilar).

| Servicio | URL |
|----------|-----|
| App Flutter | http://localhost:3000 |
| API REST | http://localhost:3000/api/tasks |

> El backend **no** queda expuesto directamente; nginx actúa como proxy en `/api/`.

## Estructura

```
Flut/
├── lib/
│   ├── main.dart
│   ├── theme/          # Colores y ThemeData
│   ├── models/         # Task, TaskFormData
│   ├── services/       # HTTP client (task_service.dart)
│   ├── providers/      # Estado global con Provider
│   ├── screens/        # HomeScreen (dashboard)
│   └── widgets/        # StatCard, TaskCard, TaskModal, etc.
├── backend/            # Express.js + pg
├── db/                 # init.sql con schema y datos de ejemplo
├── web/                # index.html, manifest.json
├── Dockerfile          # Build Flutter web → nginx
├── nginx.conf
└── docker-compose.yml
```

## API REST

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| GET | `/api/tasks` | Listar tareas (`?status=` `?priority=` `?search=`) |
| POST | `/api/tasks` | Crear tarea |
| PUT | `/api/tasks/:id` | Actualizar tarea |
| DELETE | `/api/tasks/:id` | Eliminar tarea |
| GET | `/api/health` | Health check |

## Desarrollo local (con Flutter instalado)

Si tienes Flutter instalado y quieres correr solo el frontend:

```bash
# 1. Levantar solo la base de datos y el backend
docker-compose up db backend

# 2. En task_service.dart cambiar la base URL a:
#    static const _base = 'http://localhost:4000/api';

# 3. Correr Flutter web
flutter pub get
flutter run -d chrome
```
