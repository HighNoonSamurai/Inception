#!/bin/bash
set -e

# ==============================================================================
# NGINX Entrypoint Script
# Automatically provisions TLS certificates and launches NGINX as PID 1
# ==============================================================================

mkdir -p /etc/nginx/ssl /var/log/nginx

# Generate self-signed SSL/TLS certificate if not present
if [ ! -f /etc/nginx/ssl/inception.crt ] || [ ! -f /etc/nginx/ssl/inception.key ]; then
    echo "[INFO] Generating self-signed TLS certificate for ${DOMAIN_NAME:-borabi.42.fr}..."
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=AE/ST=AbuDhabi/L=AbuDhabi/O=42/OU=42/CN=${DOMAIN_NAME:-borabi.42.fr}"
    echo "[INFO] TLS certificate generated successfully."
fi

echo "[INFO] Starting NGINX in foreground (PID 1)..."
exec nginx -g "daemon off;"
