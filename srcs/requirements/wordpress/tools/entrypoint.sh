#!/bin/bash
set -e

# ==============================================================================
# WordPress & PHP-FPM Entrypoint Script
# Idempotent setup: configures WordPress only if not already installed
# ==============================================================================

# Ensure directory exists and permissions are ready
mkdir -p /var/www/html /run/php
cd /var/www/html

# Wait for MariaDB service to be fully ready
echo "[INFO] Waiting for MariaDB service at mariadb:3306..."
while ! mariadb -h mariadb -u"${MYSQL_USER}" -p"${MYSQL_PASSWORD}" -e "USE ${MYSQL_DATABASE};" >/dev/null 2>&1; do
    sleep 2
done
echo "[INFO] MariaDB is available and ready for connections."

# Check if WordPress is already configured
if [ ! -f "/var/www/html/wp-config.php" ]; then
    echo "[INFO] WordPress not found. Starting automatic installation..."

    # Download WordPress core files
    wp core download --allow-root --path=/var/www/html

    # Generate wp-config.php
    echo "[INFO] Creating wp-config.php..."
    wp config create \
        --allow-root \
        --path=/var/www/html \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="mariadb:3306"

    # Install WordPress core and create Administrator
    echo "[INFO] Installing WordPress core..."
    wp core install \
        --allow-root \
        --path=/var/www/html \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}"

    # Create the second regular user
    echo "[INFO] Creating secondary WordPress user '${WP_USER}'..."
    wp user create "${WP_USER}" "${WP_USER_EMAIL}" \
        --role=author \
        --user_pass="${WP_USER_PASSWORD}" \
        --allow-root \
        --path=/var/www/html

    echo "[INFO] WordPress installation completed successfully."
else
    echo "[INFO] WordPress is already installed. Preserving existing installation."
fi

# Set correct ownership for web server user
chown -R www-data:www-data /var/www/html

echo "[INFO] Starting PHP-FPM 7.4 in foreground (PID 1)..."
exec /usr/sbin/php-fpm7.4 -F
