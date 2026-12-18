# Case Study 06 — Private Docker Registry with Harbor

Deploying Harbor as a private registry over HTTPS, managing projects and access, then building, pushing, and pulling a custom image through it.

## Why Harbor

- Stores images in a private registry instead of a public one.
- Access control over who can push and pull, per project.
- Built-in vulnerability scanning (Trivy).
- Replication of images between registries.

## Environment

- Linux server with Docker and Docker Compose
- Harbor `v2.11.0` (online installer)
- HTTPS with a self-signed certificate
- Harbor host: `<HARBOR_IP>`

## Repository Structure

```
case-study-06-harbor/
├── README.md
├── app/
│   ├── Dockerfile
│   └── index.html
├── config/
│   └── harbor.yml        # sanitized, no passwords
└── docs/
    └── screenshots
```

---

## Task 01 — Harbor Deployment

### 1. Download and extract the installer

```bash
wget https://github.com/goharbor/harbor/releases/download/v2.11.0/harbor-online-installer-v2.11.0.tgz
tar xzvf harbor-online-installer-v2.11.0.tgz
cd harbor/
```

### 2. Create the configuration file

```bash
cp harbor.yml.tmpl harbor.yml
```

The template stays untouched; all edits go into `harbor.yml`.

### 3. Generate a self-signed certificate

```bash
sudo apt install openssl
mkdir -p ~/harbor-certs && cd ~/harbor-certs

openssl req -newkey rsa:4096 -nodes -sha256 -keyout harbor.key \
  -x509 -days 365 -out harbor.crt \
  -subj "/CN=<HARBOR_IP>" \
  -addext "subjectAltName = IP:<HARBOR_IP>"
```

| Option | Purpose |
|---|---|
| `-newkey rsa:4096` | Generate a new RSA key, 4096 bits |
| `-nodes` | Do not protect the key with a passphrase |
| `-sha256` | Hash algorithm used to sign the certificate |
| `-keyout harbor.key` | Where the private key is saved |
| `-x509` | Self-signed certificate, no external CA |
| `-days 365` | Validity period |
| `-out harbor.crt` | The certificate Harbor presents to Docker clients |
| `-subj "/CN=..."` | Identity of the certificate owner |
| `-addext "subjectAltName=..."` | SAN entry, required by modern Docker/Go clients |

Copy the files to the path Harbor will read:

```bash
sudo mkdir -p /data/cert
sudo cp harbor.crt harbor.key /data/cert/
```

### 4. Configure `harbor.yml`

```yaml
hostname: <HARBOR_IP>

https:
  port: 443
  certificate: /data/cert/harbor.crt
  private_key: /data/cert/harbor.key

harbor_admin_password: <password>
data_volume: /data
```

### 5. Install Harbor with Trivy

```bash
sudo ./install.sh --with-trivy
```

### 6. Verify services

```bash
sudo docker compose ps
```

All services should show `healthy`.

### 7. Access the dashboard

```bash
hostname -I
```

Open `https://<HARBOR_IP>` in the browser. Username: `admin`. Password: the value of `harbor_admin_password` in `harbor.yml`.

![Harbor dashboard](docs/01-harbor-dashboard.png)

### Docker client trust

Because the certificate is self-signed, the Docker client must trust it. Place the certificate in Docker's trust directory:

```bash
sudo mkdir -p /etc/docker/certs.d/<HARBOR_IP>
sudo cp ~/harbor-certs/harbor.crt /etc/docker/certs.d/<HARBOR_IP>/ca.crt
sudo systemctl restart docker
```

Alternatively, for a quick lab, add the registry to `/etc/docker/daemon.json`:

```json
{
  "insecure-registries": ["<HARBOR_IP>"]
}
```

```bash
sudo systemctl restart docker
sudo docker compose up -d    # from the harbor/ directory, to bring Harbor back up
```

---

## Task 02 — Project and Access Management

From the Harbor dashboard:

1. **Projects → New Project**: name `devops`, access level **Private**.
2. **Administration → Users → New User**: username `developer`.
3. Open the `devops` project → **Members → User**: add `developer` with the **Developer** role.

![Private project](docs/02-project-private.png)
![Project members](docs/02-project-members.png)

### Verify unauthorized access is denied

```bash
docker logout <HARBOR_IP>
docker pull <HARBOR_IP>/devops/web-app:v1
```

Expected: `unauthorized` error.

```
<paste output here>
```

---

## Task 03 — Docker Image Creation

`app/Dockerfile`:

```dockerfile
FROM nginx:alpine
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 80
```

Build, tag as `v1`, and test locally:

```bash
cd app
docker build -t web-app:v1 .
docker images
docker run -d --name web-test -p 8080:80 web-app:v1
curl localhost:8080
docker rm -f web-test
```

```
<paste output here>
```

---

## Task 04 — Image Push

```bash
docker login <HARBOR_IP> -u developer
docker tag web-app:v1 <HARBOR_IP>/devops/web-app:v1
docker push <HARBOR_IP>/devops/web-app:v1
```

Image naming convention: `<registry>/<project>/<image>:<tag>`

```
<paste output here>
```

Verify in the dashboard: **Projects → devops → Repositories → web-app → tag v1**.

![Repository in Harbor](docs/04-harbor-repository.png)

---

## Task 05 — Image Pull and Deployment

### 1. Remove the local container and image tags

```bash
docker rm -f web-test
docker rmi web-app:v1
docker rmi <HARBOR_IP>/devops/web-app:v1
```

### 2. Confirm no local image remains

```bash
docker images
```

### 3. Pull from Harbor

```bash
docker pull <HARBOR_IP>/devops/web-app:v1
```

### 4. Run on port 8080

```bash
docker run -d --name web-app -p 8080:80 <HARBOR_IP>/devops/web-app:v1
```

### 5. Verify

```bash
curl localhost:8080
```

![Application running](docs/05-app-running.png)

---

## Verification Summary

- All Harbor services healthy
- Dashboard reachable over HTTPS
- `devops` project is private
- Unauthenticated pull denied
- Image `v1` pushed and visible in Harbor
- Image pulled from Harbor and served on port 8080

## Key Takeaways

- A private registry keeps images under your own access control.
- Project-level roles separate who can push from who can only pull.
- Self-signed certificates encrypt traffic, but clients must be told to trust them.
- Trivy scanning adds vulnerability checks to the registry itself.

## Security Notes

- No passwords, private keys, or certificates are committed to this repository.
- `harbor.yml` in `config/` is sanitized.
