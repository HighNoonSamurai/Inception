FROM debian:bullseye

# Install MariaDB server and client
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    mariadb-server \
    mariadb-client \
    bash \
    procps && \
    rm -rf /var/lib/apt/lists/*

# Copy configuration and entrypoint script
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh

# Set executable permissions
RUN chmod +x /usr/local/bin/entrypoint.sh

# Expose MariaDB default port
EXPOSE 3306

# Start container through entrypoint
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
