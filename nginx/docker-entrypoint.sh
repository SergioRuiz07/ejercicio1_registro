#!/bin/sh

set -e

CERT_DIR=/etc/nginx/certs
CERT="$CERT_DIR/server.crt"
KEY="$CERT_DIR/server.key"

mkdir -p "$CERT_DIR"

if [ ! -f "$CERT" ] || [ ! -f "$KEY" ]; then
  echo "[proxy] No hay certificado. Generando uno autofirmado..."
  openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
    -keyout "$KEY" \
    -out "$CERT" \
    -subj "/C=ES/ST=Sevilla/L=Sevilla/O=ejercicio1_registro/CN=localhost" \
    -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"
  chmod 600 "$KEY"
  echo "[proxy] Certificado generado en $CERT_DIR"
else
  echo "[proxy] Certificado ya existe, reutilizándolo."
fi

# Si se pasa un comando (p. ej. 'docker compose run --rm proxy nginx -t'),
# se ejecuta ese comando en lugar de arrancar el servidor.
if [ "$#" -gt 0 ]; then
  exec "$@"
fi

# Comprobamos la configuración antes de arrancar
nginx -t

# Nginx en primer plano: pasa a ser el proceso principal (PID 1) del contenedor
exec nginx -g 'daemon off;'
