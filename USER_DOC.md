# Inception - User Documentation

Welcome to the **Inception** infrastructure user guide. This document provides clear, step-by-step instructions for end users and administrators to operate and manage the multi-container web stack.

---

## 1. Services Provided by the Stack

The infrastructure runs three integrated services:

1. **NGINX Web Server (TLS Proxy)**
   - **Role**: Serves as the single secure entrypoint for all incoming HTTPS traffic.
   - **Protocol**: Only accepts secure connections via `TLSv1.2` or `TLSv1.3` on port `443`.
   - **Function**: Serves static assets and forwards dynamic PHP requests to WordPress.

2. **WordPress Application Server (PHP-FPM)**
   - **Role**: Runs the WordPress Content Management System (CMS) using PHP-FPM on internal port `9000`.
   - **Function**: Executes PHP code, renders web pages, and communicates directly with the database.

3. **MariaDB Database Server**
   - **Role**: Relational database engine running on internal port `3306`.
   - **Function**: Securely stores all posts, user records, configuration settings, and metadata.

---

## 2. Starting and Stopping the Project

All operational lifecycle commands are managed using standard `make` rules at the project root:

| Action | Command | Description |
| :--- | :--- | :--- |
| **Start / Build Stack** | `make` or `make up` | Creates required storage directories, builds images if necessary, and starts containers in background. |
| **Stop Stack** | `make stop` | Pauses running containers without deleting them. |
| **Resume Stack** | `make start` | Resumes previously stopped containers. |
| **Tear Down Stack** | `make down` | Gracefully shuts down and removes containers and internal networks. |
| **Check Running Status** | `make status` | Displays container health, uptime, and exposed ports. |
| **View Live Logs** | `make logs` | Streams real-time stdout/stderr output from all containers. |

---

## 3. Accessing the Website and Administration Panel

### Host Domain Resolution
Before accessing the site for the first time, ensure your local `/etc/hosts` file maps `slaissam.42.fr` to `127.0.0.1`:
```bash
echo "127.0.0.1 slaissam.42.fr" | sudo tee -a /etc/hosts
```

### Access URLs
- **Main Website**: [https://slaissam.42.fr](https://slaissam.42.fr)
- **WordPress Admin Panel**: [https://slaissam.42.fr/wp-admin](https://slaissam.42.fr/wp-admin)

> [!NOTE]
> Because the stack uses a self-signed SSL certificate, your browser will display a security warning when you first connect. Click **Advanced** and choose **Proceed to slaissam.42.fr (unsafe)** to view the website.

---

## 4. Locating and Managing Credentials

All sensitive credentials and access tokens are maintained locally in the `secrets/` directory and are ignored by git to protect system security:

| Credential Purpose | File Location | Default / Initial Identifier |
| :--- | :--- | :--- |
| **WordPress Admin Username** | `srcs/.env` | `slaissam_master` |
| **WordPress Admin Password** | `secrets/wp_admin_password.txt` | Read from file |
| **WordPress Author Username**| `srcs/.env` | `slaissam_author` |
| **WordPress Author Password**| `secrets/wp_user_password.txt` | Read from file |
| **MariaDB Application User** | `srcs/.env` / `secrets/db_password.txt` | `wp_user` |
| **MariaDB Root Password**    | `secrets/db_root_password.txt` | Read from file |

### Changing Passwords
To change an administrative or user password:
1. Update the password string in the corresponding file in `secrets/`.
2. For an existing installation, log into the WordPress dashboard at `https://slaissam.42.fr/wp-admin` using your existing credentials and update your profile password, or reset it via WP-CLI inside the container:
   ```bash
   docker exec -it wordpress wp user update slaissam_master --user_pass="NewPassword123!" --allow-root
   ```

---

## 5. Checking Service Health and Verification

To verify that all services are operational:

1. **Check Container Status**:
   ```bash
   make status
   ```
   All three containers (`nginx`, `wordpress`, `mariadb`) should have a state of `Up`.

2. **Test HTTPS & TLS Protocols**:
   ```bash
   # Test TLSv1.3 connection
   curl -Ivk --tlsv1.3 https://slaissam.42.fr

   # Test TLSv1.2 connection
   curl -Ivk --tlsv1.2 https://slaissam.42.fr
   ```

3. **Check Database Connection**:
   ```bash
   docker exec -it wordpress wp db check --allow-root
   ```
