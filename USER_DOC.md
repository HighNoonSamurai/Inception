# User Documentation (USER_DOC.md)

This guide provides end users and administrators with simple, clear instructions on interacting with, operating, and managing the Inception infrastructure.

---

## 1. Services Provided by the Stack
The infrastructure provides a complete, isolated WordPress web publishing environment:
* **NGINX Web Server:** Handles secure, encrypted web traffic over HTTPS (port 443).
* **WordPress + PHP-FPM:** The dynamic web publishing application and content management engine.
* **MariaDB Database:** The relational database managing user accounts, website posts, comments, and settings.

---

## 2. Starting and Stopping the Infrastructure
All operations are automated using the `Makefile` located at the root of the project.

### To start the services:
Run the following command in your terminal:
```bash
make up
```
*This command automatically initializes the data directories, builds the custom Docker images, and launches the containers in the background.*

### To stop the services:
```bash
make stop
```

### To completely bring down and remove containers:
```bash
make down
```

---

## 3. Accessing the Website & Admin Panel

### Website Access:
1. Ensure `/etc/hosts` includes the entry `127.0.0.1 borabi.42.fr`.
2. Open any web browser and visit:
   ```text
   https://borabi.42.fr
   ```
   *(Note: Because a self-signed certificate is used, your browser may show a security notice. Click "Advanced" -> "Proceed" to continue).*

### Administration Panel (WP-Admin):
Navigate to the administration login URL:
```text
https://borabi.42.fr/wp-admin
```

---

## 4. Locating and Managing Credentials
Credentials are stored centrally in the environment configuration file at:
```text
srcs/.env
```

### Key Credentials:
* **WordPress Administrator:**
  * **Username:** Configured under `WP_ADMIN_USER` (e.g. `borabi`).
  * **Password:** Configured under `WP_ADMIN_PASSWORD`.
* **WordPress Standard User:**
  * **Username:** Configured under `WP_USER` (e.g. `student`).
  * **Password:** Configured under `WP_USER_PASSWORD`.
* **MariaDB Database Credentials:**
  * User: `MYSQL_USER`
  * Password: `MYSQL_PASSWORD`
  * Root Password: `MYSQL_ROOT_PASSWORD`

---

## 5. Checking Service Health & Status
To verify that all containers are healthy and actively running:

### Check running container status:
```bash
make status
```
*All three services (`nginx`, `wordpress`, `mariadb`) should have a status of `Up`.*

### View real-time service logs:
```bash
make logs
```
To view logs for a single service (e.g., NGINX):
```bash
docker compose -f srcs/docker-compose.yml logs -f nginx
```
