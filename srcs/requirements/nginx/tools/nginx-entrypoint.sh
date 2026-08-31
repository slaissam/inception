#!/bin/bash
set -e

mkdir -p /etc/nginx/ssl

if [ ! -f "/etc/nginx/ssl/inception.crt" ] || [ ! -f "/etc/nginx/ssl/inception.key" ]; then
    echo "Generating SSL certificate for ${DOMAIN_NAME:-slaissam.42.fr}..."
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=FR/ST=IDF/L=Paris/O=42/OU=42/CN=${DOMAIN_NAME:-slaissam.42.fr}"
    echo "SSL certificate created successfully."
fi

echo "Starting NGINX daemon..."
exec nginx -g "daemon off;"
