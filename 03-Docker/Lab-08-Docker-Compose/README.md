# Lab 08: Multi-Container Applications with Docker Compose

This lab contains six containerized exercises: five independent Docker Compose projects and one standalone Flask image built with Docker. Each exercise lives in its own directory and can be run independently.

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
docker compose logs --tail=50 db
docker compose down
```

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

Create the required `students` table and at least three rows. This command is repeatable and avoids duplicate student IDs:

```bash
docker compose exec -T db sh -c 'PGPASSWORD="$POSTGRES_PASSWORD" psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' <<'SQL'
CREATE TABLE IF NOT EXISTS students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    course VARCHAR(100) NOT NULL
);

INSERT INTO students (student_id, student_name, course) VALUES
    (1, 'Ali', 'Docker'),
    (2, 'Sara', 'Linux'),
    (3, 'Omar', 'DevOps')
ON CONFLICT (student_id) DO NOTHING;

SELECT * FROM students ORDER BY student_id;
SQL
```

Verify persistence by bringing the stack down **without** deleting volumes, then starting it again:

```bash
docker compose down
docker compose up -d
docker compose exec -T db sh -c 'PGPASSWORD="$POSTGRES_PASSWORD" psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT * FROM students ORDER BY student_id;"'
```

The same three rows should still be present. Do not use `docker compose down -v` for this test.

## 3. MySQL and phpMyAdmin

**Directory:** `adminer-compose/php-compose/`

This stack runs MySQL with persistent storage and phpMyAdmin on host port 8091. Both services are attached to the custom Docker network named `db-net`.

```bash
cd adminer-compose/php-compose
cp .env.example .env
docker compose config
docker compose up -d
docker compose ps
docker network inspect db-net
```

Open [http://localhost:8091](http://localhost:8091). Log in with `mysql` as the server, `root` as the username, and the local `MYSQL_ROOT_PASSWORD` value from `.env`. Create a database named `senior_academy` in phpMyAdmin. The `db-net` inspection should show both the MySQL and phpMyAdmin containers attached to the network.

## 4. Custom Flask Image

**Directory:** `flask_app/`

The Flask application listens on container port 8000. The example publishes it on host port 7070.

```bash
cd flask_app
docker build -t my-flask:v1 .
docker rm -f senior-flask 2>/dev/null || true
docker run -d --name senior-flask -p 7070:8000 my-flask:v1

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

Reset the counter with an HTTP POST request. POST is intentionally used because this endpoint changes stored data; it performs the same reset operation required by the lab, while avoiding a state-changing GET request.

```bash
curl -i -X POST http://localhost:9000/reset
```

After the reset, request the home page again. The counter should start from 1:

```bash
curl -i http://localhost:9000/
```

The screenshot below records the successful POST reset, Redis value verification, and application health check.

Health check:

```bash
curl -i http://localhost:9000/health
```

![Flask Redis POST reset and health check](screenshots/reset-post-evidence.png)

### Visit Counter

![Visit counter](screenshots/counter-page.png)

### Verify Redis Persistence

Visit the home page several times and note the current count. Then restart the stack **without** removing its named volume:

```bash
curl -i http://localhost:9000/
docker compose exec -T redis redis-cli GET visits
docker compose down
docker compose up -d
docker compose ps
docker compose exec -T redis redis-cli GET visits
curl -i http://localhost:9000/
```

Immediately after `docker compose up -d`, the Redis value should match the value recorded before `down`. The final home-page request should increment that preserved value by one.

### Reset Response

The POST endpoint returns the following response when the reset succeeds:

```text
Visits counter has been reset to 0.
```

## Combined Service Status and Published Ports

A combined status screenshot will be added after the updated MySQL/phpMyAdmin stack is applied locally. The earlier capture is not embedded here because it shows the previous host port (`8082`) rather than the final lab mapping (`8091`).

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
