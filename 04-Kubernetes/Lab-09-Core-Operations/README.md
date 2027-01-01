# Kubernetes Lab 09 — Core Pod and Deployment Operations

Hands-on Kubernetes lab (Part 1) covering foundational Pod and Deployment workflows, scaling, self-healing, declarative YAML manifests with labels, and rolling updates/rollbacks.

## Lab Objectives

- Working with Pods
- Working with Deployments
- Scaling & Self-Healing
- YAML Manifests & Labels
- Rolling Updates & Rollbacks

## Prerequisites

- A running Kubernetes cluster (e.g., Minikube, Kind, k3s, or managed cluster)
- `kubectl` installed and configured

## Project Structure

```text
.
├── httpd-pod.yaml
├── httpd-deploy.yaml
├── screenshots/
│   ├── task-01-redis-pod.png
│   ├── task-02-caddy-deploy.png
│   ├── task-03-tomcat-pod.png
│   ├── task-04-redis-self-healing.png
│   ├── task-05-postgres-pod.png
│   ├── task-06-mongo-deploy.png
│   ├── task-07-yaml-labels.png
│   └── task-08-rollout-rollback.png
└── README.md
```

> **Security Note:** Passwords used in Tasks 5 and 6 below are placeholder values for lab purposes only. Never commit real credentials to a public repository.

---

## Tasks & Commands

### 1. Redis Pod (Basic)
Create and manage a single Pod running `redis:7-alpine`.

```bash
# Create the Pod
kubectl run redis-pod --image=redis:7-alpine

# List Pods and verify Running status
kubectl get pods

# Show full Pod details (node, IP address, image, and events)
kubectl describe pod redis-pod

# Run redis-cli ping without opening an interactive shell (expected: PONG)
kubectl exec redis-pod -- redis-cli ping

# Delete the Pod and verify deletion
kubectl delete pod redis-pod
kubectl get pods
```

**Output:**

![Task 1 - Redis Pod Output]<img width="1061" height="177" alt="Screenshot 2026-12-31 161039" src="https://github.com/user-attachments/assets/7ecbfa49-b0fc-4633-b604-a90bc95a7ccc" />


---

### 2. Caddy Deployment (Basic)
Create and scale a Deployment running the `caddy` web server.

```bash
# Create the Deployment
kubectl create deployment caddy-deploy --image=caddy

# List existing Deployments and created Pods
kubectl get deployments
kubectl get pods -l app=caddy-deploy

# Show detailed Deployment information
kubectl describe deployment caddy-deploy

# Scale the Deployment to 4 replicas and verify
kubectl scale deployment caddy-deploy --replicas=4
kubectl get pods -l app=caddy-deploy

# Delete the Deployment and verify its Pods are removed
kubectl delete deployment caddy-deploy
kubectl get pods -l app=caddy-deploy
```

**Output:**

![Task 2 - Caddy Deployment Output]<img width="887" height="165" alt="Screenshot 2026-12-31 205914" src="https://github.com/user-attachments/assets/71c6e31c-607e-4410-b57e-0458e2812d9f" />


---

### 3. Apache Tomcat Pod (Basic)
Create a Tomcat Pod, inspect its details and logs, then clean up.

```bash
# Create the Pod
kubectl run tomcat-pod --image=tomcat:10

# View Pod status
kubectl get pod tomcat-pod

# View Pod details and logs
kubectl describe pod tomcat-pod
kubectl logs tomcat-pod

# Delete the Pod
kubectl delete pod tomcat-pod
```

**Output:**

![Task 3 - Tomcat Pod Output]<img width="1347" height="701" alt="Screenshot 2026-12-31 212113" src="https://github.com/user-attachments/assets/59879dab-630a-4899-9cff-1b05a9db9ec3" />


---

### 4. Redis Deployment & Self-Healing (Intermediate)
Test how Kubernetes maintains the desired number of replicas.

```bash
# Create Deployment with 3 replicas
kubectl create deployment redis-deploy --image=redis:7-alpine --replicas=3
kubectl get pods -l app=redis-deploy

# Scale down to 1 replica and check which Pods were removed
kubectl scale deployment redis-deploy --replicas=1
kubectl get pods -l app=redis-deploy

# Manually delete the remaining Pod
kubectl delete pod <remaining-pod-name>

# List Pods again — a replacement Pod is automatically created
kubectl get pods -l app=redis-deploy

# Clean up
kubectl delete deployment redis-deploy
```

**Output:**

![Task 4 - Redis Deployment Self-Healing Output]<img width="1165" height="570" alt="Screenshot 2026-12-31 215019" src="https://github.com/user-attachments/assets/77f606d1-bb01-4324-b402-3390fcdde6b8" />


**Why was a new Pod created?**  
A Deployment manages a **ReplicaSet** whose reconciliation loop continuously compares the *desired state* (`replicas: 1`) with the *actual state* (`0` running Pods after manual deletion). As soon as the Pod is deleted, Kubernetes detects the mismatch and automatically schedules a new Pod with a fresh generated name to restore the desired count. This behavior is known as **self-healing**.

---

### 5. PostgreSQL Pod with Environment Variables (Basic)
Run `postgres:16` with the required password environment variable.

```bash
# Create Pod with POSTGRES_PASSWORD
kubectl run postgres-pod --image=postgres:16 --env="POSTGRES_PASSWORD=labpassword"

# View details and stream logs until PostgreSQL is ready to accept connections
kubectl describe pod postgres-pod
kubectl logs -f postgres-pod

# Delete the Pod
kubectl delete pod postgres-pod
```

**Output:**

![Task 5 - PostgreSQL Pod Output]<img width="1092" height="128" alt="Screenshot 2026-12-31 222157" src="https://github.com/user-attachments/assets/f9cd39d6-00cd-49f5-9622-f67070c05746" />


> **Note:** Omitting `POSTGRES_PASSWORD` causes the container to exit immediately, putting the Pod into `CrashLoopBackOff`.

---

### 6. MongoDB Deployment with Environment Variables (Intermediate)
Run `mongo:7` with root credentials and scale to 2 replicas.

```bash
# Create Deployment and inject root credentials
# (kubectl create deployment does not support --env directly, so we use kubectl set env)
kubectl create deployment mongo-deploy --image=mongo:7
kubectl set env deployment/mongo-deploy \
  MONGO_INITDB_ROOT_USERNAME=admin \
  MONGO_INITDB_ROOT_PASSWORD=labpassword

# Wait for rollout, then scale to 2 replicas and verify both Pods are Running
kubectl rollout status deployment/mongo-deploy
kubectl scale deployment mongo-deploy --replicas=2
kubectl get pods -l app=mongo-deploy

# Check logs of one of the Pods
kubectl logs <mongo-pod-name>

# Clean up
kubectl delete deployment mongo-deploy
```

**Output:**

![Task 6 - MongoDB Deployment Output](screenshots/task-06-mongo-deploy.png)

> **Tip:** Because `kubectl create deployment` runs before `kubectl set env`, the initial Pod may briefly restart before the updated ReplicaSet rolls out. In production, define environment variables directly inside a YAML manifest.

---

### 7. YAML Manifests & Labels (Intermediate)
Deploy objects declaratively using `httpd-pod.yaml` and `httpd-deploy.yaml`.

```bash
# Apply both manifests
kubectl apply -f httpd-pod.yaml -f httpd-deploy.yaml

# List all Pods matching app=frontend (expected: 3 Pods — 1 standalone + 2 from Deployment)
kubectl get pods -l app=frontend

# Show labels on all Pods
kubectl get pods --show-labels

# Change the tier label on frontend-pod from web to backend
kubectl label pod frontend-pod tier=backend --overwrite
kubectl get pod frontend-pod --show-labels

# Delete both objects using their YAML manifests
kubectl delete -f httpd-pod.yaml -f httpd-deploy.yaml
```

**Output:**

![Task 7 - YAML Manifests and Labels Output]<img width="1231" height="590" alt="Screenshot 2027-01-01 143158" src="https://github.com/user-attachments/assets/d3595b90-7f98-46ba-9500-6a802506c286" />


---

### 8. Rolling Updates & Rollbacks (Advanced)
Upgrade a Redis Deployment from `7.2` to `7.4`, record the change cause, and roll back to revision 1.

```bash
# 1. Create Deployment with 4 replicas using redis:7.2
kubectl create deployment redis-rollout --image=redis:7.2 --replicas=4
kubectl rollout status deployment/redis-rollout

# 2. Update the image to redis:7.4 and add a change-cause annotation
kubectl set image deployment/redis-rollout redis=redis:7.4
kubectl annotate deployment/redis-rollout \
  kubernetes.io/change-cause="Updated Redis image from redis:7.2 to redis:7.4" --overwrite

# Watch rollout status until completion
kubectl rollout status deployment/redis-rollout

# 3. Inspect rollout history and confirm the annotation appears
kubectl rollout history deployment/redis-rollout

# 4. Roll back to revision 1 and verify Pods are running redis:7.2 again
kubectl rollout undo deployment/redis-rollout --to-revision=1
kubectl rollout status deployment/redis-rollout
kubectl describe deployment redis-rollout | grep -i image
kubectl get pods -l app=redis-rollout -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.spec.containers[0].image}{"\n"}{end}'

# 5. Clean up
kubectl delete deployment redis-rollout
```

**Output:**

![Task 8 - Rolling Update and Rollback Output]<img width="1330" height="698" alt="Screenshot 2027-01-01 143807" src="https://github.com/user-attachments/assets/028756e7-046e-4086-91eb-a28623d4fabf" />
