COMPOSE_FILE = ./srcs/docker-compose.yml
DATA_DIR_WP  = /home/slaissam/data/wordpress
DATA_DIR_DB  = /home/slaissam/data/mariadb

.PHONY: all up down stop start build clean fclean re status logs

all: build up

init:
	@mkdir -p $(DATA_DIR_WP) $(DATA_DIR_DB) 2>/dev/null || docker run --rm -v /home:/home debian:bullseye-slim bash -c "mkdir -p $(DATA_DIR_WP) $(DATA_DIR_DB) && chmod -R 777 /home/slaissam"

build: init
	docker compose -f $(COMPOSE_FILE) build

up: init
	docker compose -f $(COMPOSE_FILE) up -d

down:
	docker compose -f $(COMPOSE_FILE) down

stop:
	docker compose -f $(COMPOSE_FILE) stop

start:
	docker compose -f $(COMPOSE_FILE) start

status:
	docker compose -f $(COMPOSE_FILE) ps

logs:
	docker compose -f $(COMPOSE_FILE) logs -f

clean: down
	@echo "Removing stopped containers and unused networks..."
	@docker container prune -f

fclean: down
	@echo "Performing full cleanup (images, volumes, networks, data)..."
	@docker compose -f $(COMPOSE_FILE) down -v --rmi all --remove-orphans || true
	@docker run --rm -v /home/slaissam/data:/data debian:bullseye-slim rm -rf /data/wordpress /data/mariadb || true
	@echo "Full clean completed."

re: fclean all
