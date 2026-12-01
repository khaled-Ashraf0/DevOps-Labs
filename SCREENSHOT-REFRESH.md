# Screenshot Refresh Guide

Use this guide to replace only the evidence images affected by the recent code and Compose changes. Capture screenshots from the Linux VM or Docker host where you actually run the labs. Do not use an illustrative image as proof of an execution.

## Screenshot organization

Each lab or case study keeps its own `screenshots/` directory. Images are stored inside the directory belonging to the lab they document; there is no shared repository-wide screenshots folder. This file is only the central instruction guide.

## 1. Lab 04 — Disk Checker

From the repository root, run:

```bash
cd 01-Linux-Administration/Lab-04-Finalizing-Linux-Administration
sudo install -m 0755 scripts/disk_checker.sh /usr/local/bin/disk_checker.sh
sudo /usr/local/bin/disk_checker.sh
sudo tail -n 10 /var/log/disk_health.log
```

Capture one terminal screenshot showing the script invocation, its actual output, and the log tail. Save it as:

```text
01-Linux-Administration/Lab-04-Finalizing-Linux-Administration/screenshots/disk-checker-current.webp
```

The reported percentage and normal/warning message depend on the actual filesystem usage. Do not edit the result to force a particular percentage.

## 2. Lab 08 — Flask/Redis POST Reset

Start the updated stack:

```bash
cd 03-Docker/Lab-08-Docker-Compose/flask-redis
docker compose config
docker compose up -d --build
docker compose ps
curl -i -X POST http://localhost:9000/reset
curl -i http://localhost:9000/health
```

Capture the terminal showing the running services, the successful **POST** request to `/reset`, its HTTP response, and the health check. Save it as:

```text
03-Docker/Lab-08-Docker-Compose/screenshots/reset-post-evidence.webp
```

The reset must be shown as `POST`, not as a browser visit or a GET request.

## 3. Lab 08 — Docker Compose Services and Ports

From the repository root, start the five Compose projects. The command creates local `.env` files from examples only when they do not already exist:

```bash
cd 03-Docker/Lab-08-Docker-Compose
ROOT="$PWD"

for project in apache-mongo-compose adminer-compose adminer-compose/php-compose wp-compose flask-redis; do
  (
    cd "$ROOT/$project"
    if [ -f .env.example ] && [ ! -f .env ]; then
      cp .env.example .env
    fi
    docker compose config >/dev/null
    docker compose up -d
  )
done

docker compose ls
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

Capture the final `docker compose ls` and `docker ps` table in one terminal screenshot. It should show container names, running/healthy status where available, and published host ports. Save it as:

```text
03-Docker/Lab-08-Docker-Compose/screenshots/compose-status-and-ports.png
```

If a service is still starting or unhealthy, do not hide it; inspect its logs and resolve the issue before taking the final evidence screenshot.

## What does not need a new screenshot

The Lab 03 Bash screenshots can remain as they are, provided their visible outputs still match the current scripts. The Flask app and database web-interface screenshots in Lab 08 also do not need refreshing solely because Compose health checks, credentials, or port bindings changed; the service-status screenshot above is the relevant evidence for those changes.

## Before sharing screenshots

- Show the command and its real output in the same image.
- Keep text readable; maximize the terminal rather than shrinking the font.
- Hide real passwords, access tokens, private IPs, and unrelated personal information.
- Do not modify terminal output or manufacture a successful result.
