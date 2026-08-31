# Inception - Developer Documentation

This document provides technical documentation for developers on setting up, building, running, maintaining, and extending the Inception containerized infrastructure.

---

## 1. Environment Setup from Scratch

### System Prerequisites
Ensure the host machine is running a Linux environment with the following packages installed:
```bash
sudo apt-get update
sudo apt-get install -y docker.io docker-compose-plugin make curl openssl
```

Ensure the current user belongs to the `docker` group:
```bash
sudo usermod -aG docker $USER
newgrp docker
```

Add local DNS host resolution in `/etc/hosts`:
```bash
sudo sh -c 'echo "127.0.0.1 slaissam.42.fr" >> /etc/hosts'
```

### Configuration Files and Secrets Setup
Clone the repository and inspect the configuration files:

1. **Environment Variables (`srcs/.env`)**:
   Contains non-sensitive application settings (domain, database name, usernames):
   ```ini
   DOMAIN_NAME=slaissam.42.fr
   MYSQL_DATABASE=wordpress
   MYSQL_USER=wp_user
   WP_TITLE=Inception
   WP_ADMIN_USER=slaissam_master
   WP_ADMIN_EMAIL=slaissam_master@student.42.fr
   WP_USER=slaissam_author
   WP_EMAIL=slaissam_author@student.42.fr
   DATA_PATH=/home/slaissam/data
   ```

2. **Secrets (`secrets/`)**:
   Populate local secret files (ignored by git):
   ```bash
   mkdir -p secrets
   echo "wp_user_password_here"       > secrets/db_password.txt
   echo "mariadb_root_password_here"  > secrets/db_root_password.txt
   echo "wp_admin_password_here"      > secrets/wp_admin_password.txt
   echo "wp_regular_password_here"    > secrets/wp_user_password.txt
   chmod 600 secrets/*.txt
   ```

---

## 2. Build and Launch Workflow

The project uses `Makefile` to interface with `docker compose`.

### Building Images
```bash
# Build all Docker images without starting containers
make build
```
This triggers Docker to parse each service Dockerfile located in:
- `srcs/requirements/mariadb/Dockerfile`
- `srcs/requirements/wordpress/Dockerfile`
- `srcs/requirements/nginx/Dockerfile`

### Launching the Stack
```bash
# Initialize data directories, build images, and run in background
make all
```

### Process Lifecycle and PID 1 Verification
To ensure process supervisor compliance (PID 1) and avoid orphan zombie processes or hacky infinite loops:
- `mariadb`: Runs `mysqld --user=mysql --console` as PID 1.
- `wordpress`: Runs `/usr/sbin/php-fpm7.4 -F` as PID 1.
- `nginx`: Runs `nginx -g "daemon off;"` as PID 1.

Verify PID 1 with:
```bash
docker exec nginx ps aux
docker exec wordpress ps aux
docker exec mariadb ps aux
```

---

## 3. Container & Volume Management Commands

### Common Developer Commands
- **Check running status**:
  ```bash
  docker compose -f srcs/docker-compose.yml ps
  ```
- **Inspect container logs**:
  ```bash
  docker compose -f srcs/docker-compose.yml logs -f [service_name]
  ```
- **Execute an interactive shell inside a container**:
  ```bash
  docker exec -it nginx bash
  docker exec -it wordpress bash
  docker exec -it mariadb bash
  ```
- **List Docker volumes**:
  ```bash
  docker volume ls
  docker volume inspect wp_data
  docker volume inspect db_data
  ```
- **List Docker networks**:
  ```bash
  docker network ls
  docker network inspect inception_network
  ```

---

## 4. Persistent Storage Architecture

Persistent storage is decoupled from container lifecycles using **Docker Named Volumes** configured with host bind backing (`type: none`, `o: bind`).

### Directory Layout on Host
Data is mapped directly onto the host filesystem at `/home/slaissam/data/`:
- `/home/slaissam/data/wordpress`: Contains WordPress core PHP files, plugins, uploads, themes, and `wp-config.php`.
- `/home/slaissam/data/mariadb`: Contains MariaDB system tables, InnoDB database files, and transaction logs.

### Persistence Mechanism
1. When containers start for the first time, named volumes bind-mount the host directories into the container target paths (`/var/www/html` and `/var/lib/mysql`).
2. When containers are stopped or recreated with `make down` and `make up`, data on the host remains unchanged.
3. Running `make fclean` will explicitly purge both containers, volumes, and host directories to allow full re-initialization testing.
