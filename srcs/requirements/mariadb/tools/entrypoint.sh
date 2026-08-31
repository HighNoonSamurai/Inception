#!/bin/bash
set -e

# ==============================================================================
# MariaDB Idempotent Entrypoint Script
# Handles initial setup, prevents duplicate DB creation, ensures graceful handling
# ==============================================================================

# Ensure runtime and log directories exist with correct permissions
mkdir -p /run/mysqld /var/lib/mysql /var/log/mysql
chown -R mysql:mysql /run/mysqld /var/lib/mysql /var/log/mysql

# Check if database has already been initialized
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    echo "[INFO] Database '${MYSQL_DATABASE}' not found. Initializing new database..."

    # Install base database system tables
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql --skip-test-db > /dev/null

    # Create temporary init SQL file
    TEMP_INIT="/tmp/init.sql"
    cat << EOF > ${TEMP_INIT}
USE mysql;
FLUSH PRIVILEGES;

DELETE FROM mysql.user WHERE User='';
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';

CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF

    echo "[INFO] Bootstrapping database configuration..."
    # Run mysqld in bootstrap mode to apply SQL commands safely without starting network socket
    mysqld --user=mysql --bootstrap < ${TEMP_INIT}
    rm -f ${TEMP_INIT}

    echo "[INFO] MariaDB database '${MYSQL_DATABASE}' initialized successfully."
else
    echo "[INFO] Database '${MYSQL_DATABASE}' already exists in persistent volume. Skipping initialization."
fi

echo "[INFO] Starting MariaDB server (PID 1)..."
# Exec ensures mysqld becomes PID 1 to receive SIGTERM / SIGINT for graceful shutdown
exec mysqld --user=mysql --console
