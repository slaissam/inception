#!/bin/bash
set -e

# Read passwords from Docker secrets if available
if [ -f "/run/secrets/db_password" ]; then
    MYSQL_PASSWORD=$(cat /run/secrets/db_password | tr -d '\r\n')
fi

if [ -f "/run/secrets/wp_admin_password" ]; then
    WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password | tr -d '\r\n')
fi

if [ -f "/run/secrets/wp_user_password" ]; then
    WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password | tr -d '\r\n')
fi

mkdir -p /var/www/html /run/php

echo "Waiting for MariaDB service to be ready on mariadb:3306..."
until mariadb -h mariadb -u "${MYSQL_USER}" -p"${MYSQL_PASSWORD}" -e "SHOW DATABASES;" > /dev/null 2>&1; do
    echo "MariaDB is unavailable or authenticating - sleeping 2 seconds..."
    sleep 2
done
echo "MariaDB connection verified successfully."

cd /var/www/html

if [ ! -f "/var/www/html/wp-config.php" ]; then
    echo "WordPress config not found. Setting up WordPress..."

    if [ ! -f "/var/www/html/index.php" ]; then
        wp core download --path=/var/www/html --allow-root
    fi

    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --path=/var/www/html \
        --allow-root

    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --path=/var/www/html \
        --allow-root

    echo "Creating regular user '${WP_USER}'..."
    wp user create "${WP_USER}" "${WP_EMAIL}" \
        --role=author \
        --user_pass="${WP_USER_PASSWORD}" \
        --path=/var/www/html \
        --allow-root

    echo "WordPress installation and configuration completed."
fi

chown -R www-data:www-data /var/www/html

echo "Starting PHP-FPM daemon..."
exec /usr/sbin/php-fpm7.4 -F
