# Solution — res-1

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web-with-proxy
  namespace: res-1
spec:
  containers:
  - name: web
    image: nginx:1.25-alpine
    resources:
      requests: {cpu: 100m, memory: 128Mi}
      limits:   {cpu: 250m, memory: 256Mi}
  - name: proxy
    image: busybox:1.36
    command: ["sleep", "3600"]
    resources:
      requests: {cpu: 50m, memory: 32Mi}
      limits:   {cpu: 100m, memory: 64Mi}
---
apiVersion: v1
kind: Pod
metadata:
  name: critical
  namespace: res-1
spec:
  containers:
  - name: critical
    image: nginx:1.25-alpine
    resources:
      requests: {cpu: 200m, memory: 128Mi}    # requests == limits for every container → Guaranteed
      limits:   {cpu: 200m, memory: 128Mi}
```

Imperative for single-container Pods:
`kubectl run critical --image=nginx:1.25-alpine --dry-run=client -o yaml` then add resources, or for
Deployments `kubectl set resources deploy/x -c web --requests=cpu=100m,memory=128Mi --limits=cpu=250m,memory=256Mi`.

| QoS | Rule |
|---|---|
| Guaranteed | every container has cpu+memory limits, and requests == limits |
| Burstable | at least one container has a request or limit |
| BestEffort | no requests or limits at all |

Units: `1` CPU = `1000m`; `0.5` = `500m`. Memory `Mi`/`Gi` = powers of 2, `M`/`G` = powers of 10 (`128M` ≠ `128Mi`).
Resources of a running Pod cannot be changed in place with `kubectl edit` – recreate the Pod (`kubectl replace --force -f`).
