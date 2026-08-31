FROM debian:bullseye

# Install NGINX and OpenSSL
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    nginx \
    openssl \
    bash && \
    rm -rf /var/lib/apt/lists/*

# Copy configuration and entrypoint
COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY tools/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh

# Expose HTTPS port only (Port 80 is strictly prohibited per subject)
EXPOSE 443

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
