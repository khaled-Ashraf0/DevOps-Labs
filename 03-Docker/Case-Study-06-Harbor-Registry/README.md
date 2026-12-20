# Case Study 06: Private Harbor Registry & Docker Image Lifecycle

This lab documents setting up a self-hosted **Harbor v2.15.5** private container registry on Ubuntu 22.04 with self-signed TLS certificates, managing private projects and user roles, and performing the full Docker image lifecycle (build, tag, push, pull, and deploy).

---

## Task 01 — Harbor Installation & SSL Configuration

### 1. Download Harbor offline installer
```bash
wget https://github.com/goharbor/harbor/releases/download/v2.15.5/harbor-offline-installer-v2.15.5.tgz
```
![Download Harbor](./screenshots/instal.png)

### 2. Extract the installer archive
```bash
tar -xzvf harbor-offline-installer-v2.15.5.tgz
```
![Extract Harbor Archive](./screenshots/tar.png)

### 3. Generate self-signed SSL certificates
```bash
cd harbor
openssl req -newkey rsa:4096 -nodes -sha256 -keyout harbor.key -x509 -days 365 -out harbor.crt -subj "/CN=127.0.1.1"
```
![Generate SSL Certificate](./screenshots/cert.png)

### 4. Configure `harbor.yml` with SSL certificate
![Harbor YAML SSL Configuration](./screenshots/cert.yml.png)

---

## Task 02 — Project & Access Management
- Created a **Private** project named `devops`.
- Assigned user **`khaled`** with the **Developer** role inside `devops`.

![Harbor Project and Members](./screenshots/harbor-web.png)

---

## Task 03 — Docker Image Creation (`v1`)
Created a simple NGINX web app (`index.html`) and custom `Dockerfile`, then built and tested `my-web-app:v1`.

**`index.html`:**
```html
<h1>Hello from DevOps App - Version 1</h1>
```

**`Dockerfile`:**
```dockerfile
FROM 127.0.1.1/project/nginxharbor:latest
COPY index.html /usr/share/nginx/html/index.html
```

```bash
docker build -t my-web-app:v1 .
docker run -d --name test-app -p 8081:80 my-web-app:v1
curl http://localhost:8081
docker rm -f test-app
```

---

## Task 04 — Image Push to Harbor
Authenticated with Harbor, tagged `my-web-app:v1`, and pushed it to the private `devops` project.

```bash
docker login 127.0.1.1 -u khaled
docker tag my-web-app:v1 127.0.1.1/devops/my-web-app:v1
docker push 127.0.1.1/devops/my-web-app:v1
```

![Docker Push v1 to Harbor](./screenshots/push.png)

---

## Task 05 — Image Pull & Deployment (`v1`)
Pulled `127.0.1.1/devops/my-web-app:v1` from Harbor and deployed it on port `8080`.

```bash
docker pull 127.0.1.1/devops/my-web-app:v1
docker run -d --name my-app -p 8080:80 127.0.1.1/devops/my-web-app:v1
curl http://localhost:8080
```

**Output:**
```html
<h1>Hello from DevOps App - Version 1</h1>
```

![Docker Pull and Deploy v1](./screenshots/pull.png)
