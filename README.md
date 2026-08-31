*This activity has been created as part of the 42 curriculum by borabi.*

# Inception - System Administration & Virtualization

## Description
The **Inception** project is a system administration exercise designed to broaden knowledge of containerization and microservices infrastructure using **Docker** and **Docker Compose**. 

The goal is to design and deploy a secure, modular, and resilient web infrastructure comprising three isolated services:
1. **NGINX**: The sole public entrypoint serving encrypted web traffic over HTTPS (TLSv1.2/TLSv1.3 on port 443).
2. **WordPress + PHP-FPM**: The application layer configured headlessly via WP-CLI.
3. **MariaDB**: The relational database management system configured with idempotent bootstrapping and automated volume persistence.

All services are built from custom Dockerfiles using the penultimate stable version of Debian (`debian:bullseye`), managed under an isolated custom bridge network, and backed by Docker named volumes linked to host storage.

---

## Project Architecture & Design Choices

### Architectural Comparisons

#### 1. Virtual Machines vs Docker
* **Virtual Machines (VMs):** Virtualize the physical hardware layer via a hypervisor (e.g., KVM, VMware). Each VM runs a complete guest operating system with dedicated kernel, system binaries, and allocated resources. This introduces significant compute overhead and slower boot times.
* **Docker (Containers):** Virtualizes at the operating system layer. Containers share the host Linux kernel while isolating processes, network interfaces, and mount namespaces. This results in near-native CPU/memory performance, instant startup, and lightweight portability.

#### 2. Secrets vs Environment Variables
* **Environment Variables (`.env`):** Injected into process environments. While effective for general configuration (domain names, ports, user handles), they may be visible via process inspection commands (`docker inspect`, `ps -ef`) if not handled cautiously.
* **Docker Secrets:** Securely mount sensitive data (passwords, TLS private keys) directly into in-memory temporary files (`/run/secrets/`) within the container without exposing them to environment listings or image layers.

#### 3. Docker Network vs Host Network
* **Docker Network (Custom Bridge):** Creates an isolated software bridge. Containers communicate securely using service names (internal DNS resolution) without exposing internal ports (e.g., 3306, 9000) to the outside world.
* **Host Network:** Bypasses network virtualization; containers directly bind to the host's network interfaces. This removes network isolation and poses security vulnerabilities in multi-tenant environments.

#### 4. Docker Volumes vs Bind Mounts
* **Named Volumes:** Managed by Docker and isolated from the host lifecycle. They provide higher portability, easier backups, and decouple container storage from host directory permissions. In this project, named volumes are explicitly mapped with local driver options to satisfy the persistent host directory requirement.
* **Bind Mounts:** Directly map arbitrary host file paths into the container. While flexible for local development, they tightly couple the container to the host filesystem layout and permission model.

---

## Instructions

### Prerequisites
* Operating System: Linux (Debian/Ubuntu recommended)
* Installed packages: `docker`, `docker-compose-plugin`, `make`, `openssl`
* Domain entry in `/etc/hosts`:
  ```text
  127.0.0.1    borabi.42.fr
  ```

### Quick Start
1. Clone the repository and navigate to the project directory.
2. Launch the infrastructure:
   ```bash
   make up
   ```
3. Open your browser and navigate to:
   ```text
   https://borabi.42.fr
   ```

### Lifecycle Commands
* `make up` / `make all`: Build and start containers in detached mode.
* `make stop`: Stop running containers.
* `make start`: Start stopped containers.
* `make down`: Stop and remove containers and network.
* `make clean`: Prune unused Docker images and cached artifacts.
* `make fclean`: Deep purge of all containers, images, volumes, and persistent host data.
* `make re`: Full clean rebuild and execution from scratch.
* `make logs`: Stream consolidated container logs.

---

## Resources & AI Usage

### References
* [Docker Official Documentation](https://docs.docker.com/)
* [NGINX Core & SSL Module Documentation](https://nginx.org/en/docs/)
* [MariaDB Server Knowledge Base](https://mariadb.com/kb/en/)
* [WP-CLI Command Reference](https://developer.wordpress.org/cli/commands/)
* [12-Factor App Methodology](https://12factor.net/)

### AI Usage Declaration
* AI was utilized as an architectural assistant to structure the modular Dockerfiles, review GNU Makefile targets, and synthesize educational walkthrough documents (`1.md` through `7.md`).
* All scripts, security protocols, and idempotency logic were reviewed, tested, and validated against the 42 project requirements.
