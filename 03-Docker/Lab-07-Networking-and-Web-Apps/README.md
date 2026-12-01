# Lab 07: Custom Docker Images, Bridge Networking, and Web Apps

This lab practices building custom Nginx and Flask images, connecting containers through a user-defined bridge network, and committing a modified container as a new image.

## Environment and Prerequisites

- Docker Engine installed and running
- Docker CLI access
- `curl` on the host for HTTP checks
- Run commands from this lab directory unless a command explicitly changes directory

## Repository Layout

- `my-portfolio/Dockerfile` — custom Nginx image and static web content
- `my-portfolio/.dockerignore` — excludes the nested Flask project from the Nginx build context
- `my-portfolio/nginx.conf` — Nginx virtual-host configuration
- `my-portfolio/docker/` — Flask application, Dockerfile, and requirements
- `screenshots/` — terminal evidence for the four tasks

## Task 1: Build and Run a Custom Nginx Image

The Nginx process listens on container port `9090`; the same port is published on the host.

```bash
docker build -t my-portfolio:v1 ./my-portfolio

# Remove an earlier lab container if it exists
docker rm -f portfolio-web 2>/dev/null || true

docker run -d --name portfolio-web -p 9090:9090 my-portfolio:v1

# Verify the HTTP response
curl -i http://localhost:9090
docker ps --filter name=portfolio-web
```

![Task 1 output](screenshots/task1.png)

## Task 2: User-Defined Bridge Network and Container DNS

Containers attached to the same user-defined bridge network can resolve one another by container name.

```bash
# Create the network only if it does not already exist
docker network inspect network_lab7 >/dev/null 2>&1 || docker network create network_lab7

# Remove previous test containers so the commands can be repeated
docker rm -f web test7 2>/dev/null || true

docker run -d --name web --network network_lab7 httpd:2.4-alpine
docker run -d --name test7 --network network_lab7 httpd:2.4-alpine

# Resolve "web" from the second container and fetch its default page
docker exec test7 wget -qO- http://web
docker network inspect network_lab7
```

![Task 2 output](screenshots/task2.png)

## Task 3: Create a New Image with docker commit

This task demonstrates the difference between building an image from a Dockerfile and committing a changed running container.

```bash
# Ensure these lab containers do not already exist
docker rm -f temp-nginx new-nginx 2>/dev/null || true

docker run -d --name temp-nginx -p 8085:80 nginx:alpine

# Change the default page inside the running container
docker exec temp-nginx sh -c 'echo "<h1>Custom Nginx v1 - Khaled Ashraf</h1>" > /usr/share/nginx/html/index.html'

# Save the container filesystem changes as a new image
docker commit temp-nginx my-nginx:v1

# Run a new container from the committed image
docker rm -f temp-nginx
docker run -d --name new-nginx -p 8086:80 my-nginx:v1

curl -i http://localhost:8086
```

![Task 3 output](screenshots/task3.png)

> **Engineering note:** `docker commit` is useful for learning and capturing an ad-hoc container change. For reproducible application builds, prefer a Dockerfile so the image can be rebuilt and reviewed from source.

## Task 4: Containerize a Python Flask App

The Flask application listens on container port `8080`. Host port `9000` is mapped to it.

> **Development-server note:** This lab uses Flask's built-in development server for learning. For production deployments, use a production WSGI server (such as Gunicorn or uWSGI) behind an appropriate reverse proxy.

```bash
docker build -t flask-app:v1 ./my-portfolio/docker

docker rm -f my-flask 2>/dev/null || true
docker run -d --name my-flask -p 9000:8080 flask-app:v1

curl -i http://localhost:9000
docker logs my-flask
```

![Task 4 output](screenshots/task4.png)

## Verification Checklist

- [ ] Custom Nginx image builds successfully.
- [ ] Nginx responds on `http://localhost:9090`.
- [ ] Containers on `network_lab7` resolve one another by name.
- [ ] The committed image serves the modified page on port 8086.
- [ ] Flask responds on host port 9000.

## Cleanup

Remove only the containers and network created by this lab:

```bash
docker rm -f portfolio-web web test7 temp-nginx new-nginx my-flask 2>/dev/null || true
docker network rm network_lab7 2>/dev/null || true
```

The images `my-portfolio:v1`, `my-nginx:v1`, and `flask-app:v1` are left in place so you can inspect or reuse them. Remove them separately only when you no longer need them.

## What I Learned

- How Docker build context affects files available to a Dockerfile.
- How container ports differ from host-published ports.
- How user-defined bridge networks provide container name resolution.
- How to verify an application from both inside and outside a container.
- Why Dockerfiles provide a more repeatable build process than manual container changes.
