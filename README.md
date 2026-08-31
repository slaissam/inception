*This project has been created as part of the 42 curriculum by slaissam.*

# Inception

## Description

The **Inception** project is a system administration challenge focused on virtualization and container orchestration using **Docker** and **Docker Compose**. The goal is to build a secure, resilient, and multi-container web infrastructure running on a personal virtual machine without using pre-packaged monolithic images.

The infrastructure consists of three isolated services communicating over a private Docker network:
1. **NGINX**: The sole public gateway to the infrastructure, strictly exposing port `443` over `TLSv1.2` or `TLSv1.3`.
2. **WordPress + PHP-FPM**: The dynamic content management system powered by FastCGI (PHP-FPM) listening on port `9000`.
3. **MariaDB**: The relational database management system storing all WordPress relational data on port `3306`.

All containers are custom-built from Dockerfiles using `debian:bullseye-slim` (penultimate stable Debian), follow the single-responsibility principle, run foreground server daemons directly as PID 1, and persist data in dedicated named volumes bound to `/home/slaissam/data`.

---

## Instructions

### Prerequisites

- A Linux environment (e.g. Debian, Ubuntu, or WSL2).
- `docker` (version 20.10+ or higher) and `docker compose` plugin.
- `make`.
- Domain resolution: Add the following entry to your `/etc/hosts` file:
  ```bash
  127.0.0.1 slaissam.42.fr
  ```

### Secrets Setup

Ensure the secret files exist in the `secrets/` directory (these files are ignored by git for security):
- `secrets/db_password.txt`: Database user password.
- `secrets/db_root_password.txt`: MariaDB root password.
- `secrets/wp_admin_password.txt`: WordPress administrator password.
- `secrets/wp_user_password.txt`: WordPress regular user password.

### Compilation & Execution

Use the root `Makefile` to control the entire lifecycle of the application:

```bash
# Build Docker images and start containers in detached mode
make

# Check container status
make status

# View live container logs
make logs

# Stop containers
make stop

# Restart stopped containers
make start

# Tear down containers and networks
make down

# Clean unused Docker resources
make clean

# Full teardown: remove containers, images, volumes, networks, and persistent data
make fclean

# Complete rebuild from scratch
make re
```

Access the website at: [https://slaissam.42.fr](https://slaissam.42.fr)  
Access the WordPress Administration panel at: [https://slaissam.42.fr/wp-admin](https://slaissam.42.fr/wp-admin)

---

## Project Description & Architecture Choices

### Docker & Infrastructure Design

Instead of deploying a monolithic image (like LAMP/LEMP in one container) or pulling third-party application images, every component in this infrastructure is built from scratch using minimal Debian slim base images. Each service runs in its own isolated container and is assigned a single responsibility:
- NGINX handles TLS termination and static assets, proxying `.php` scripts to WordPress via FastCGI.
- PHP-FPM executes PHP code and interacts with the MariaDB container over the internal Docker network.
- MariaDB manages database storage without opening external host ports.

### Comparisons

#### 1. Virtual Machines vs Docker
| Feature | Virtual Machines (VMs) | Docker (Containers) |
| :--- | :--- | :--- |
| **Architecture** | Hypervisor (Type 1 or 2) virtualizing full hardware. | Container engine sharing host OS kernel with namespaces/cgroups. |
| **Operating System** | Runs a complete, independent Guest OS per VM. | Uses host kernel; contains only application binaries and libraries. |
| **Resource Overhead**| Heavy CPU, RAM, and disk footprint (gigabytes per VM). | Extremely lightweight and fast boot times (megabytes per container). |
| **Isolation** | Strong hardware-level isolation. | Process-level isolation using kernel features (PID, NET, MNT). |
| **Use Case in Inception** | Host environment for our isolated Docker development. | Lightweight microservice units for individual services. |

#### 2. Secrets vs Environment Variables
| Feature | Environment Variables (`.env`) | Docker Secrets |
| :--- | :--- | :--- |
| **Storage & Visibility** | Visible in plain text in process tables (`ps`, `/proc`), inspect logs, and container specs. | Stored in memory / mounted temporarily into `/run/secrets/` with restricted permissions. |
| **Security Risk** | Accidentally logged, leaked in child processes, or exposed via debug pages. | High security; isolated from environment variables and inaccessible to unauthorized processes. |
| **Git Safety** | Must be ignored in git, but non-sensitive configs can stay in `.env`. | Sensitive passwords and keys are saved in local files or secret stores outside version control. |
| **Usage in Inception** | Non-sensitive configs (domain name, usernames, titles, paths) stored in `srcs/.env`. | Passwords (DB user/root passwords, WordPress passwords) stored in `secrets/` and mounted securely. |

#### 3. Docker Network vs Host Network
| Feature | Docker Bridge Network | Host Network (`network: host`) |
| :--- | :--- | :--- |
| **Isolation** | Private virtual subnet created specifically for containers. | Container shares host network namespace directly. |
| **Port Management** | Only mapped ports are exposed to the outside world; internal services communicate by DNS name. | All listening ports are immediately open on the host; port collisions can occur. |
| **Security** | High security: MariaDB (`3306`) and WordPress (`9000`) are invisible to the outside host network. | Low security: Bypasses network isolation and exposes internal daemon ports. |
| **Subject Rule** | Mandatory: dedicated custom bridge network with internal DNS resolution. | Strictly forbidden by 42 guidelines. |

#### 4. Docker Volumes vs Bind Mounts
| Feature | Docker Named Volumes | Host Bind Mounts |
| :--- | :--- | :--- |
| **Management** | Fully managed by Docker engine lifecycle (`docker volume ls/rm`). | Direct pointer to arbitrary host paths without Docker metadata management. |
| **Portability** | High portability across different operating systems and storage drivers. | Dependent on host file system layout and host-specific path permissions. |
| **Implementation** | Configured with Docker local volume driver pointing to persistent host targets (`/home/slaissam/data/*`). | Directly mapping `./path:/path` in container definition. |
| **Subject Rule** | Named volumes with explicit driver configuration are mandatory; simple bind mounts are forbidden. | Direct ad-hoc bind mounts without named volume declarations are disallowed. |

---

## Resources

### References & Documentation
- [Official Docker Documentation](https://docs.docker.com/)
- [Docker Compose Specification](https://docs.docker.com/compose/compose-file/)
- [NGINX Official Documentation](https://nginx.org/en/docs/)
- [PHP-FPM Configuration Reference](https://www.php.net/manual/en/install.fpm.configuration.php)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)
- [WP-CLI Command Reference](https://developer.wordpress.org/cli/commands/)
- [Mozilla SSL Configuration Generator](https://ssl-config.mozilla.org/)

### Use of Artificial Intelligence
AI assistance was utilized during this project strictly adhering to Chapter IV of the 42 subject:
- **Planning & Verification**: AI was used to parse project constraints, structure the architecture plan, cross-check evaluation criteria, and generate validation workflows.
- **Troubleshooting & Documentation**: AI assisted in formatting configuration comparisons and structuring technical documentation (`USER_DOC.md` and `DEV_DOC.md`).
- **Code Authorship & Quality Control**: All generated Dockerfiles, entrypoint scripts, and compose definitions were critically reviewed, verified for PID 1 compliance, and tested to ensure absence of hacky loops or security anti-patterns.
