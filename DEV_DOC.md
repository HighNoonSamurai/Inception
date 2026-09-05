# Developer Documentation (DEV_DOC.md)

This documentation provides engineers and DevOps developers with technical guidelines to set up, build, manage, and debug the Inception infrastructure.

---

## 1. Environment Setup from Scratch

### Prerequisites
* **Host Operating System:** Linux (Ubuntu 20.04+, Debian 11+, or Linux VM).
* **Core Utilities:** `docker`, `docker-compose-plugin`, `make`, `openssl`, `curl`, `git`.

### Step-by-Step Setup:
1. **Local Domain Configuration:**
   Add domain resolution to `/etc/hosts`:
   ```bash
   echo "127.0.0.1 borabi.42.fr" | sudo tee -a /etc/hosts
   ```
2. **Environment File Configuration:**
   Create and verify the configuration file at `srcs/.env`.
   Ensure variables `DOMAIN_NAME`, `DATA_PATH`, `MYSQL_*`, and `WP_*` are configured.
3. **Data Directories:**
   Persistent host storage directories are located at:
   * `/home/borabi/data/mariadb`
   * `/home/borabi/data/wordpress`

---

## 2. Build & Launching Architecture

### Build Pipeline:
When running `make up`:
1. `init_dirs` executes `mkdir -p` to guarantee storage paths exist.
2. `docker compose up -d --build` builds the custom images:
   * **MariaDB Image:** Installs database server and configures socket/networking bindings.
   * **WordPress Image:** Installs PHP-FPM, necessary PHP extensions, and WP-CLI.
   * **NGINX Image:** Installs NGINX and OpenSSL, sets up TLSv1.2/TLSv1.3 configuration.
3. Services connect to the dedicated bridge network `inception_network`.
4. Named volumes attach to their respective container mount points.

---

## 3. Container & Volume Management Commands

### Common Developer Commands:
* **Build and Run:**
  ```bash
  make up
  ```
* **Check Live Processes (inside containers):**
  ```bash
  docker top mariadb
  docker top wordpress
  docker top nginx
  ```
* **Execute Interactive Shell inside Container:**
  ```bash
  docker exec -it mariadb bash
  docker exec -it wordpress bash
  docker exec -it nginx bash
  ```
* **Inspect Network Configuration:**
  ```bash
  docker network inspect inception_network
  ```
* **Inspect Named Volumes:**
  ```bash
  docker volume inspect mariadb_data
  docker volume inspect wordpress_data
  ```
* **Deep System Reset:**
  ```bash
  make fclean
  ```

---

## 4. Data Storage & Persistence Mechanism

### Storage Breakdown:
1. **Database Persistence:**
   * **Container Path:** `/var/lib/mysql`
   * **Host Path:** `/home/borabi/data/mariadb`
   * **Volume Name:** `mariadb_data`
   * **Mechanism:** MariaDB files, tables, and transactional logs are stored directly on the host. When the container stops or restarts, existing data is detected by `entrypoint.sh` preventing re-initialization.

2. **WordPress Code & Uploads Persistence:**
   * **Container Path:** `/var/www/html`
   * **Host Path:** `/home/borabi/data/wordpress`
   * **Volume Name:** `wordpress_data`
   * **Mechanism:** Core files, themes, plugins, and user-uploaded media persist across rebuilds. NGINX mounts this same volume in read-only mode (`:ro`) to serve static assets efficiently without risking file tampering.
