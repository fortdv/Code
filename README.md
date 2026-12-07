# Catálogo documental local

Aplicación de muestra para consultar un catálogo simulado de documentos administrativos. Incluye interfaz estática Nginx y API Flask coordinadas con Docker Compose. No usa datos personales, documentos reales, credenciales ni servicios remotos.

## Arquitectura

```mermaid
flowchart LR
  B["Navegador"] -->|"127.0.0.1:8081"| N["Frontend Nginx"]
  N -->|"red privada, api:5000"| A["API Flask"]
  A -->|"montaje de solo lectura"| D["catálogo JSON de ejemplo"]
```

El frontend publica `127.0.0.1:8081`. Nginx sirve la página y enruta `/api/` y `/health` a `api:5000` por la red privada. La API no publica puertos al anfitrión. El catálogo JSON se monta como solo lectura. El archivo `.env.example` permite cambiar el puerto si 8081 está ocupado.

## Requisitos e inicio

Requiere Docker Desktop con Docker Compose v2 iniciado. Desde esta carpeta:

```powershell
Copy-Item .env.example .env
# Si 8081 también está ocupado, edita FRONTEND_PORT en .env.
docker compose --env-file .env up -d --build
docker compose --env-file .env ps
```

Abrir `http://127.0.0.1:8081`. La interfaz permite buscar por texto y filtrar por categoría. La lista JSON está en `/api/documentos`; el estado del servicio, en `/health`.

## Validación y evidencias

```powershell
docker compose --env-file .env.example -f compose.yaml config -q
python -m pip install -r api/requirements.txt
python -m unittest discover -s api -p "test_*.py" -v
python -m py_compile api/app.py api/test_app.py
node --check frontend/app.js
.\scripts\collect-evidence.ps1 -StartServices
```

El script guarda fecha, resultados de pruebas, estado de servicios, salud de contenedores, logs y respuestas HTTP en `evidencias/`. No detiene los servicios al terminar. Para detenerlos manualmente:

```powershell
docker compose --env-file .env.example -f compose.yaml down --remove-orphans
```

El workflow `.github/workflows/ci-pipeline.yml` también valida Compose, ejecuta pruebas unitarias, construye imágenes, inicia los servicios, consulta `/health` y `/api/documentos` por el frontend, recoge logs y detiene el entorno. Se activa con cambios en `main` o `master`, solicitudes de integración o ejecución manual (`workflow_dispatch`). La rama predeterminada de este repositorio es `master`. La ejecución en GitHub requiere que el proyecto esté en un repositorio GitHub.

## Seguridad y configuración

`.env.example` contiene valores no sensibles. `.gitignore` excluye `.env`, cachés y entornos virtuales. La API queda en una red privada y el frontend se enlaza a loopback. El catálogo se monta como solo lectura, Flask se ejecuta con usuario sin privilegios y Nginx agrega encabezados básicos de seguridad. Compose verifica la salud de la API y del frontend antes de considerar operativo el entorno.

## Mejoras posibles

Para una evolución productiva propondría almacenamiento persistente, autenticación por roles, auditoría de consultas, respaldos, escaneo de imágenes y pruebas de interfaz. Los datos actuales son de ejemplo y permanecen estáticos.