# Lab 08: Docker & Docker Compose

## 1. Basic Docker Compose: Apache & MongoDB (`apache-mongo-compose`)
- **Files:** [`apache-mongo-compose/docker-compose.yml`](apache-mongo-compose/docker-compose.yml)
- **Summary:** Running multi-service containers (`httpd` and `mongo`) on port `8085` with `restart: always`.

![Task 1 Output](screenshots/compose-config.png)

---

## 2. PostgreSQL & Adminer (`adminer-compose`)
- **Files:** [`adminer-compose/docker-compose.yml`](adminer-compose/docker-compose.yml)
- **Summary:** Deploying PostgreSQL alongside **Adminer** on port `8090` with persistent storage and SQL query execution.

![Task 2 Output](screenshots/wordpress.png)

---

## 3. MySQL & phpMyAdmin (`adminer-compose/php-compose`)
- **Files:** [`adminer-compose/php-compose/docker-compose.yml`](adminer-compose/php-compose/docker-compose.yml)
- **Summary:** Connecting a MySQL database container with **phpMyAdmin** on port `8082` over a custom bridge network.

![Task 3 Output](screenshots/php.png)

---

## 4. Custom Flask Image (`flask_app`)
- **Files:** [`flask_app/`](flask_app/) (`Dockerfile`, `app.py`, `requirements.txt`)
- **Summary:** Containerizing a Python Flask application using a custom `Dockerfile` (`python:3.12-alpine`) exposed on port `7070`.

![Task 4 Output](screenshots/snior.png)

---

## 5. WordPress & MariaDB (`wp-compose`)
- **Files:** [`wp-compose/`](wp-compose/) (`docker-compose.yml`, `.env.example`)
- **Summary:** Multi-container deployment using `.env` variables, `depends_on`, and `restart: unless-stopped` on port `8092`.

![Task 5 Output](screenshots/Screenshot%202026-11-30%20201351.png)

---

## 6. Flask & Redis Visit Counter (`flask-redis`)
- **Files:** [`flask-redis/`](flask-redis/) (`docker-compose.yml`, `Dockerfile`, `app.py`, `requirements.txt`)
- **Summary:** Persistent state management using Redis AOF (`--appendonly yes`) and a named volume (`redis_data`) on port `9000`.

### Visit Counter (`/`)
![Task 6 Counter](screenshots/counter-page.png)

### Counter Reset (`/reset`)
![Task 6 Reset](screenshots/reset.png)
