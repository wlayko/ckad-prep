# Solution — res-4

```bash
kubectl -n res-4 get pods
#   memory-hog-…   0/1  CrashLoopBackOff / OOMKilled   (RESTARTS growing)
#   analytics-…    0/1  Pending
kubectl -n res-4 describe pod -l app=memory-hog | grep -A3 "Last State"   # Reason: OOMKilled, Exit Code 137
kubectl -n res-4 describe pod -l app=analytics | grep -A3 Events          # 0/N nodes available: Insufficient cpu
```

- **OOMKilled** → the container used more memory than its **limit** → raise the limit.
- **Pending / Insufficient cpu** → the **request** is bigger than any node can offer → lower the request.

```bash
kubectl -n res-4 set resources deploy memory-hog -c stress --requests=memory=128Mi --limits=memory=256Mi
kubectl -n res-4 set resources deploy analytics -c analytics --requests=cpu=100m --limits=cpu=200m
kubectl -n res-4 rollout status deploy memory-hog
kubectl -n res-4 rollout status deploy analytics
kubectl -n res-4 get pods                     # Running, RESTARTS 0
kubectl top pods -n res-4                     # if metrics-server is installed
```

Requests → used by the **scheduler** (does a node have room?). Limits → enforced at **runtime**
(CPU is throttled, memory over the limit → OOMKill).
