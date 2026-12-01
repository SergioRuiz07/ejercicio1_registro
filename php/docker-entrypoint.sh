#!/bin/sh
# Script de arranque del contenedor de la aplicación Symfony.
set -e

# Solo preparamos la app cuando se arranca PHP-FPM (y no, por ejemplo,
# con 'docker compose run app php bin/console ...').
if [ "$1" = "php-fpm" ]; then
  echo "[app] Calentando la caché de Symfony (APP_ENV=$APP_ENV)..."
  php bin/console cache:warmup --no-interaction

  # Las migraciones crean/actualizan las tablas en la BD del contenedor 'db'.
  # docker-compose garantiza (healthcheck) que MariaDB ya acepta conexiones.
  if [ -d migrations ]; then
    echo "[app] Ejecutando migraciones de Doctrine..."
    php bin/console doctrine:migrations:migrate --no-interaction --allow-no-migration
  fi
fi

# 'exec' sustituye este script por el proceso principal (php-fpm),
# que pasa a ser el PID 1 y recibe correctamente las señales de parada.
exec "$@"
