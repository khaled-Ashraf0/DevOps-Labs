# Lab 07: Custom Docker Images, Bridge Networking & Web Apps

Hands-on Docker lab covering building custom Nginx and Python Flask images with `Dockerfile`, container-to-container DNS resolution over a custom bridge network, and saving container changes with `docker commit`.

## Structure
- `my-portfolio/` — Custom Nginx configuration, static HTML pages, and `Dockerfile`
- `my-portfolio/docker/` — Python Flask app (`app.py`) and its `Dockerfile`
- `screenshots/` — Terminal outputs verifying each task

---

## Task 1: Custom Nginx Image (`Dockerfile`)
Built a custom Nginx image serving static HTML pages on port `9090`.

```bash
cd my-portfolio
docker build -t my-portfolio:v1 .
docker run -d --name portfolio-web -p 9090:9090 my-portfolio:v1
curl -i http://localhost:9090
```
![Task 1 Output](screenshots/task1.png)

---

## Task 2: Custom Bridge Network & DNS Resolution
Created a user-defined bridge network so containers can resolve each other by container name.

```bash
docker network create network_lab7
docker run -d --name web --network network_lab7 httpd:alpine
docker run -d --name test7 --network network_lab7 httpd:alpine
docker exec test7 wget -qO- http://web
```
![Task 2 Output](screenshots/task2.png)

---

## Task 3: Creating an Image from a Running Container (`docker commit`)
Modified `index.html` inside a running Nginx container and committed the state into a reusable image.

```bash
docker run -d --name temp-nginx -p 8085:80 nginx:alpine
docker exec temp-nginx sh -c 'echo "<h1>Custom Nginx v1 - Khaled Ashraf</h1>" > /usr/share/nginx/html/index.html'
docker commit temp-nginx my-nginx:v1
docker rm -f temp-nginx
docker run -d --name new-nginx -p 8086:80 my-nginx:v1
curl http://localhost:8086
```
![Task 3 Output](screenshots/task3.png)

---

## Task 4: Containerizing a Python Flask App
Packaged a Python Flask application into a container image and exposed it on host port `9000`.

```bash
cd my-portfolio/docker
docker build -t flask-app:v1 .
docker run -d --name my-flask -p 9000:8080 flask-app:v1
curl http://localhost:9000
docker logs my-flask
```
![Task 4 Output](screenshots/task4.png)
docker run -d --name new-nginx -p 8086:80 my-nginx:v1
curl http://localhost:8086
```
![Task 3 Output](screenshots/task3.png)

---

## Task 4: Containerizing a Python Flask App
Packaged a Python Flask application into a container image and exposed it on host port `9000`.

```bash
cd my-portfolio/docker
docker build -t flask-app:v1 .
docker run -d --name my-flask -p 9000:8080 flask-app:v1
curl http://localhost:9000
docker logs my-flask
```
![Task 4 Output](screenshots/task4.png)
