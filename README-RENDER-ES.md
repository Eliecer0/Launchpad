# Publicar Launchpad en Render (Docker)

Este proyecto original usa Ruby 2.2.1 y Rails 4.2.10. Render ya no permite esa versión en su runtime Ruby nativo. Se agregó un Dockerfile para conservar temporalmente el entorno histórico, sin cambiar el código de la aplicación.

## Configuración en Render

1. Abre el servicio de Launchpad en Render.
2. Ve a **Settings → Build → Source → Edit**.
3. Conserva el repositorio `Eliecer0/Launchpad` y la rama `master`.
4. Selecciona **Docker** como Runtime y deja la ruta del Dockerfile como `./Dockerfile`.
5. Guarda y vuelve a desplegar.

## Variables de entorno

Configura:
- `RAILS_ENV=production`
- `RAILS_SERVE_STATIC_FILES=true`
- `SECRET_KEY_BASE`: genera un valor secreto largo en Render.
- `DATABASE_URL`: URL de una base PostgreSQL de Render.

La configuración de base de datos de producción está preparada para leer `DATABASE_URL`.

## Advertencia

Ruby 2.2.1, Rails 4.2.10 y Debian Jessie están fuera de soporte. Este contenedor sirve como intento de compatibilidad para una demostración, no como despliegue moderno con datos sensibles. Las dependencias antiguas pueden requerir más ajustes de compilación.
