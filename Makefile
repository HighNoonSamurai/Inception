# ==============================================================================
# Makefile for Inception Project (42 Curriculum)
# Automates deployment, service lifecycle, and system cleanup
# ==============================================================================

NAME        = inception
COMPOSE_DIR = srcs
COMPOSE_FILE= $(COMPOSE_DIR)/docker-compose.yml
DATA_DIR    = /home/borabi/data

all: up

# Build and start all services in detached mode
up: init_dirs
	@echo "[+] Starting $(NAME) infrastructure..."
	@docker compose -f $(COMPOSE_FILE) up -d --build

# Create host persistent storage directories if they do not exist
init_dirs:
	@mkdir -p $(DATA_DIR)/mariadb
	@mkdir -p $(DATA_DIR)/wordpress

# Stop all running containers without removing resources
stop:
	@echo "[-] Stopping $(NAME) containers..."
	@docker compose -f $(COMPOSE_FILE) stop

# Start existing stopped containers
start:
	@echo "[+] Starting $(NAME) containers..."
	@docker compose -f $(COMPOSE_FILE) start

# Stop and remove containers and networks
down:
	@echo "[-] Bringing down $(NAME) services..."
	@docker compose -f $(COMPOSE_FILE) down

# Clean up containers, networks, and untagged images
clean: down
	@echo "[-] Cleaning Docker cache and dangling images..."
	@docker system prune -f

# Full cleanup: removes containers, images, named volumes, and host data
fclean: down
	@echo "[-] Performing deep system cleanup (removing images, volumes, data)..."
	@docker system prune -a --volumes -f
	@docker volume rm -f mariadb_data wordpress_data 2>/dev/null || true
	@sudo rm -rf $(DATA_DIR)/mariadb/* $(DATA_DIR)/wordpress/* 2>/dev/null || true
	@echo "[+] Full cleanup completed."

# Re-build and restart everything from scratch
re: fclean all

# Display container status
status:
	@docker compose -f $(COMPOSE_FILE) ps

# View real-time logs
logs:
	@docker compose -f $(COMPOSE_FILE) logs -f

.PHONY: all up init_dirs stop start down clean fclean re status logs
