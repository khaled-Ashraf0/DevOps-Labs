# Docker & Docker Compose Labs

1. **Custom Flask Image (`flask_app`):** Containerizing a Python Flask application using a custom `Dockerfile` (`python:3.12-alpine`).
2. **WordPress & MariaDB (`wp-compose`):** Multi-container deployment using `.env` variables, `depends_on`, and `restart: unless-stopped`.
3. **Flask & Redis Visit Counter (`flask-redis`):** Persistent state management using Redis AOF (`--appendonly yes`) and a named volume (`redis_data`).
