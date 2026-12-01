# Lab 08: Multi-Container Applications with Docker Compose

This lab contains six Compose exercises. Each project lives in its own directory and can be started independently.

## Prerequisites

- Docker Engine
- Docker Compose plugin (`docker compose`)
- Host ports used by these labs must be available
- Copy each `.env.example` to `.env` where required; never commit real credentials

**Working-directory rule:** First change to `03-Docker/Lab-08-Docker-Compose/`. Each `cd` command below assumes you start from that module directory. Run each project block in a fresh terminal opened at that directory, or return to that directory before starting the next project.

```bash
cd /path/to/DevOps-Labs/03-Docker/Lab-08-Docker-Compose
```

> These examples are for local learning. The sample credentials in `.env.example` are placeholders for disposable labs, not production secrets. Images use explicit major/minor tags where practical; review the upstream image lifecycle before using them in real deployments.

## 1. Apache and MongoDB

**Directory:** `apache-mongo-compose/`

This stack runs an Apache HTTP server on host port 8085 and a MongoDB service with a named data volume. MongoDB is not published to the host in this exercise; the containers communicate on the Compose network.

```bash
cd apache-mongo-compose
cp .env.example .env
docker compose config
docker compose up -d
docker compose ps
curl -I http://localhost:8085
docker compose logs --tail=50
```

> **Screenshot refresh:** The previous Compose configuration image predates the current Compose files. It is retained in the screenshots folder for reference, but is no longer presented as current evidence. Capture the running services and published ports using the [Screenshot Refresh Guide](../../SCREENSHOT-REFRESH.md).

## 2. PostgreSQL and Adminer

**Directory:** `adminer-compose/`

PostgreSQL stores its data in a named volume. Adminer is available at `http://localhost:8090` and is configured to use the Compose service name `db` as its database server.

```bash
cd adminer-compose
cp .env.example .env
docker compose config
docker compose up -d
docker compose ps
```

Adminer login values:

- System: PostgreSQL
- Server: `db`
- Username: value of `POSTGRES_USER` in `.env`
- Password: value of `POSTGRES_PASSWORD` in `.env`
- Database: value of `POSTGRES_DB` in `.env`

Open [http://localhost:8090](http://localhost:8090).

## 3. MySQL and phpMyAdmin

**Directory:** `adminer-compose/php-compose/`

This stack runs MySQL with persistent storage and phpMyAdmin on host port 8082.

```bash
cd adminer-compose/php-compose
cp .env.example .env
docker compose config
docker compose up -d
docker compose ps
```

Open [http://localhost:8082](http://localhost:8082). Use `mysql` as the server name and the database credentials from the local `.env` file.

## 4. Custom Flask Image

**Directory:** `flask_app/`

The Flask application listens on container port 8000. The example publishes it on host port 7070.

```bash
cd flask_app
docker build -t senior-flask:v1 .
docker rm -f senior-flask 2>/dev/null || true
docker run -d --name senior-flask -p 7070:8000 senior-flask:v1

curl -i http://localhost:7070
curl -i http://localhost:7070/about
docker logs senior-flask
```

![Flask application output](screenshots/flask-app.png)

## 5. WordPress and MariaDB

**Directory:** `wp-compose/`

The stack uses environment variables, a MariaDB health check, and named volumes for both database and WordPress files. The application is published on host port 8092.

```bash
cd wp-compose
cp .env.example .env
docker compose config
docker compose up -d
docker compose ps
docker compose logs --tail=100
```

Open [http://localhost:8092](http://localhost:8092) and complete the WordPress setup.

![WordPress output](screenshots/Screenshot%202026-11-30%20201351.png)

## 6. Flask and Redis Visit Counter

**Directory:** `flask-redis/`

A Flask application uses Redis to store a visit counter. Redis persistence is enabled with append-only file (AOF) mode and a named volume. Redis is checked for readiness before the web service starts.

> **Development-server note:** The Flask application uses the built-in development server for this learning exercise. It is not a production WSGI deployment.

```bash
cd flask-redis
docker compose config
docker compose up -d --build
docker compose ps
```

Open [http://localhost:9000](http://localhost:9000) to increment the counter.

Reset the counter with an HTTP POST request:

```bash
curl -i -X POST http://localhost:9000/reset
```

The screenshot below records the successful POST reset, Redis value verification, and application health check.

Health check:

```bash
curl -i http://localhost:9000/health
```

![Flask Redis POST reset and health check](screenshots/reset-post-evidence.webp)

### Visit Counter

![Visit counter](screenshots/counter-page.png)

### Reset Response

The POST endpoint returns the following response when the reset succeeds:

```text
Visits counter has been reset to 0.
```

## Combined Service Status and Published Ports

The screenshot below records all five Compose projects running together. It includes the published host ports and the health status where a service defines a health check.

![Docker Compose projects, container status, and published ports](screenshots/compose-status-and-ports.webp)

The separate `flask-app` container visible in the container list belongs to the standalone custom Flask image exercise in this lab; it is not part of the five Compose projects.

## Operational Commands

Run these commands from the relevant project directory:

```bash
# Validate Compose configuration without starting containers
docker compose config

# Inspect service and container status
docker compose ps

# Follow service logs
docker compose logs -f

# Stop and remove containers and the project network
docker compose down
```

To remove named volumes too, use `docker compose down -v`. **This permanently deletes the lab's persisted database or Redis data**, so use it only when you intentionally want a clean reset.

## Common Troubleshooting

- **Port is already allocated:** Change the host side of the port mapping or stop the process/container already using that port.
- **Database UI cannot connect:** Use the Compose service name (for example, `db` or `mysql`) as the database hostname, not `localhost`.
- **Environment variable warning:** Ensure you copied `.env.example` to `.env` in the project directory and populated the required values.
- **Database is still starting:** Check `docker compose ps` and `docker compose logs db`; health checks may need time to pass.
- **Data disappeared:** Check whether `docker compose down -v` was used. Named volumes are removed by that command.

## What I Learned

- How Compose creates a project network and starts related services.
- How service names provide stable DNS names within a Compose project.
- How to persist application and database state with named volumes.
- How to use health checks and dependency conditions.
- How to separate local configuration from committed example configuration.
