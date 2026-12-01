# =====================================================================
# Dockerfile multistage para una aplicación Symfony
# ---------------------------------------------------------------------
# Un único Dockerfile con 4 etapas (stages):
#   1. base  → PHP-FPM + extensiones que necesita Symfony
#   2. build → instala dependencias con Composer y compila los assets
#   3. app   → imagen FINAL de la aplicación (PHP-FPM, sin Composer)
#   4. proxy → imagen FINAL de Nginx con los ficheros de public/
# docker-compose elige qué imagen construir con 'target: app' o
# 'target: proxy'.
# =====================================================================

# ---------------------------------------------------------------------
# ETAPA 1: base
# ---------------------------------------------------------------------
# Imagen oficial de PHP con FPM (FastCGI Process Manager) sobre Alpine.
# Versión concreta (8.3) en lugar de 'latest' → despliegues reproducibles.
FROM php:8.3-fpm-alpine AS base

# Script que simplifica la instalación de extensiones PHP en imágenes oficiales.
COPY --from=mlocati/php-extension-installer:2 /usr/bin/install-php-extensions /usr/local/bin/

# Extensiones necesarias:
# - pdo_mysql → conexión a MariaDB/MySQL desde Doctrine
# - intl      → internacionalización (formularios, validador, fechas...)
# - opcache   → caché de bytecode PHP (imprescindible en producción)
# - zip       → la usa Composer para descomprimir paquetes
RUN install-php-extensions pdo_mysql intl opcache zip

# Configuración PHP de producción (php.ini-production) + nuestros ajustes.
RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"
COPY php/conf.d/app.ini $PHP_INI_DIR/conf.d/zz-app.ini

WORKDIR /var/www/html

# ---------------------------------------------------------------------
# ETAPA 2: build (compilación y empaquetado)
# ---------------------------------------------------------------------
FROM base AS build

# Traemos el binario de Composer desde su imagen oficial.
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV APP_ENV=prod \
    COMPOSER_ALLOW_SUPERUSER=1

# 1º solo los ficheros de dependencias → si no cambian, Docker reutiliza
#    la capa de 'composer install' (el orden importa para la caché).
COPY composer.json composer.lock symfony.* ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-progress --no-interaction

# 2º el resto del código fuente (filtrado por .dockerignore).
COPY . .

# Autoloader optimizado + scripts de Symfony (cache:clear, assets:install,
# importmap:install...) + compilación de assets si el proyecto usa AssetMapper.
RUN composer dump-autoload --no-dev --classmap-authoritative \
 && composer run-script --no-dev post-install-cmd \
 && if [ -f importmap.php ]; then php bin/console asset-map:compile; fi \
 && mkdir -p var public/uploads \
 && rm -rf var/cache/* var/log/*

# ---------------------------------------------------------------------
# ETAPA 3: app (ejecución) → imagen final de PHP-FPM
# ---------------------------------------------------------------------
FROM base AS app

LABEL maintainer="Sergio Ruiz Ortiz" \
      description="ejercicio1_registro - Aplicación Symfony (PHP-FPM)"

ENV APP_ENV=prod

# Copiamos SOLO el resultado de la etapa build (sin Composer ni cachés),
# con el usuario www-data como propietario (lo necesita para var/ y uploads).
COPY --from=build --chown=www-data:www-data /var/www/html /var/www/html

COPY php/docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh
RUN chmod +x /usr/local/bin/docker-entrypoint.sh

# Usuario sin privilegios (buena práctica de seguridad).
USER www-data

# PHP-FPM escucha en el 9000 (FastCGI, NO HTTP): solo lo usa Nginx.
EXPOSE 9000

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["php-fpm"]

# ---------------------------------------------------------------------
# ETAPA 4: proxy → imagen final de Nginx
# ---------------------------------------------------------------------
FROM nginx:1.27-alpine AS proxy

RUN apk add --no-cache openssl

# Nginx sirve directamente los estáticos (CSS, JS, imágenes, uploads),
# así que necesita su propia copia de public/ generada en la etapa build.
COPY --from=build /var/www/html/public /var/www/html/public

# Carpeta de uploads con el mismo UID/GID que www-data en Alpine (82),
# por si es este contenedor el que inicializa el volumen compartido.
RUN mkdir -p /var/www/html/public/uploads && chown -R 82:82 /var/www/html/public/uploads

COPY nginx/nginx.conf /etc/nginx/nginx.conf
COPY nginx/docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

EXPOSE 80 443

ENTRYPOINT ["/docker-entrypoint.sh"]
