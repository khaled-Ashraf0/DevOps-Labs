# Case Study 07 — Production Web App Scaling: Autoscaling, Node Maintenance & Rollback

Running a web application on Kubernetes that scales automatically under load, stays available during node maintenance, and recovers from a bad release without downtime.

**Requirement:** at least 2 `web-app` pods must stay available at all times, during scaling, rollouts, and maintenance.

## Environment

- Kubernetes (kubeadm): 1 control plane + 2 worker nodes
- Ubuntu Server, containerd
- metrics-server in `kube-system`
- Application image: `registry.k8s.io/hpa-example`

## Repository Structure

```
case-study-07-hpa-pdb/
├── README.md
├── manifests/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── hpa.yaml
│   └── pdb.yaml
└── docs/
    └── screenshots
```

---

## Task 01 — Cluster & Metrics Verification

```bash
kubectl get nodes -o wide
kubectl get pods -n kube-system | grep metrics-server
kubectl top nodes
```

- All nodes are `Ready`, roles and Kubernetes versions confirmed.
- metrics-server is `Running` and reports CPU and memory for the nodes.

```
<paste output here>
```

![Nodes]<img width="1230" height="292" alt="nods" src="https://github.com/user-attachments/assets/0eb56855-15b8-4daf-b597-215fb42ce5dd" />


---

## Task 02 — High-Availability Application Deployment

Manifests: [`deployment.yaml`](manifests/deployment.yaml), [`service.yaml`](manifests/service.yaml)

| Setting | Value |
|---|---|
| Replicas | 2 |
| Container port | 80 |
| CPU request / limit | 200m / 500m |
| Memory request / limit | 128Mi / 256Mi |
| Update strategy | RollingUpdate, `maxUnavailable: 0`, `maxSurge: 1` |
| Service | `web-svc`, ClusterIP, port 80 |

```bash
kubectl apply -f manifests/deployment.yaml -f manifests/service.yaml
kubectl get pods -o wide
kubectl get endpoints web-svc
```

`maxUnavailable: 0` means an old pod is only removed once its replacement is Ready, which is what keeps the app up during updates.

```
<paste output here>
```

![Pods and endpoints].<img width="1622" height="182" alt="endpoint" src="https://github.com/user-attachments/assets/f4024af1-b1a7-44d1-b4a5-ce5378da2742" />


---

## Task 03 — Horizontal Pod Autoscaler

Manifest: [`hpa.yaml`](manifests/hpa.yaml) — min 2, max 6, target CPU 50%.

```bash
kubectl apply -f manifests/hpa.yaml
kubectl get hpa
```

The HPA computes utilization as a percentage of the pod's CPU **request** (200m), so 50% means about 100m per pod.

```
<paste output here>
```

![HPA]<img width="1180" height="87" alt="hpa" src="https://github.com/user-attachments/assets/4e42c7e3-f4cb-4513-b41c-d106019086ac" />


---

## Task 04 — Pod Disruption Budget

Manifest: [`pdb.yaml`](manifests/pdb.yaml) — `minAvailable: 2`.

```bash
kubectl apply -f manifests/pdb.yaml
kubectl get pdb
```

With 2 replicas and `minAvailable: 2`, `ALLOWED DISRUPTIONS` is `0`.

```
<paste output here>
```

![PDB]<img width="945" height="75" alt="pdb" src="https://github.com/user-attachments/assets/2816b437-5311-4c2c-9fae-7765dbc5b9ac" />


---

## Task 05 — Load Testing & Dynamic Scaling

Watch the HPA and pods in two terminals:

```bash
kubectl get hpa web-app -w
kubectl get pods -l app=web-app -w
```

Generate load from a temporary pod:

```bash
kubectl run load-generator --image=busybox:1.28 --restart=Never -it --rm -- \
  /bin/sh -c "while sleep 0.01; do wget -q -O- http://web-svc; done"
```

Observed:

- CPU utilization rose above the 50% target.
- Replicas scaled from 2 up toward 6.
- After stopping the load and waiting out the stabilization window (about 5 minutes), replicas returned to 2.

___
## Task 06 — Troubleshooting

### Issue 1: HPA shows `<unknown>/50%`

| | |
|---|---|
| **Symptom** | `kubectl get hpa` shows `<unknown>/50%` in TARGETS |
| **Root cause** | `<fill in: metrics-server not running / missing CPU request>` |
| **Fix** | `<fill in>` |
| **Verification** | `kubectl get hpa web-app` shows a real percentage |

### Issue 2: New pods stuck in `Pending`

| | |
|---|---|
| **Symptom** | Scaled pods stay `Pending` |
| **Root cause** | `<fill in: insufficient CPU on the workers, from pod events>` |
| **Fix** | `<fill in>` |
| **Verification** | `kubectl get pods -l app=web-app -o wide` shows all `Running` |

Diagnosis commands used:

```bash
kubectl describe hpa web-app
kubectl describe pod <pending-pod>
kubectl describe node <worker> | grep -A8 "Allocated resources"
```

---

## Task 07 — Node Maintenance & Zero-Downtime Rollback

### Node drain

```bash
kubectl cordon <worker-node>
kubectl drain <worker-node> --ignore-daemonsets --delete-emptydir-data
```

With only 2 replicas and `minAvailable: 2`, the drain stalled and kept retrying with:
`Cannot evict pod as it would violate the pod's disruption budget`.

Raising the HPA minimum to 3 made `ALLOWED DISRUPTIONS` equal to 1, so the drain could evict one pod at a time:

```bash
kubectl patch hpa web-app -p '{"spec":{"minReplicas":3}}'
```

At least 2 pods stayed available throughout. Afterwards:

```bash
kubectl uncordon <worker-node>
kubectl patch hpa web-app -p '{"spec":{"minReplicas":2}}'
```

![Drain blocked]<img width="1507" height="131" alt="drain" src="https://github.com/user-attachments/assets/4f9d8b7f-42c6-49e2-8d0d-0c4b9d0bca9f" />
<img width="1632" height="190" alt="uncardon" src="https://github.com/user-attachments/assets/69f82078-f412-4c2c-a40b-f6e711bfe3df" />


### Bad release and rollback

```bash
kubectl set image deployment/web-app web-app=registry.k8s.io/hpa-example:wrong-tag
kubectl get pods -l app=web-app
kubectl rollout undo deployment/web-app
kubectl rollout status deployment/web-app
```

The new pod went into `ImagePullBackOff`, while the old pods stayed `Running` and kept serving traffic because of `maxUnavailable: 0`. The rollback restored the previous revision.

```
<paste output here>
```

![Rollback]<img width="1612" height="155" alt="tag" src="https://github.com/user-attachments/assets/8b20c52c-5b17-4eed-933d-93793d4cb770" />
<img width="1116" height="175" alt="rollout" src="https://github.com/user-attachments/assets/dfab4343-6801-419d-a443-88688de78f8b" />


---

## Verification Summary

- Nodes Ready and metrics available
- Deployment with zero-downtime rolling updates
- HPA scales between 2 and 6 replicas on CPU
- PDB blocks evictions that would drop below 2 available pods
- Autoscaling validated under real load
- Node drained and a bad release rolled back without downtime

## Key Takeaways

- The HPA percentage is relative to the CPU request, so requests must be set.
- A PDB can block a drain; replica count has to leave room for at least one disruption.
- `maxUnavailable: 0` keeps the old version serving while a broken release fails to start.
