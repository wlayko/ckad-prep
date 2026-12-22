# Solution — res-3

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: container-defaults
  namespace: res-3
spec:
  limits:
  - type: Container
    default:              # default LIMITS
      cpu: 500m
      memory: 256Mi
    defaultRequest:       # default REQUESTS
      cpu: 100m
      memory: 64Mi
    max:
      cpu: "1"
      memory: 512Mi
```

```bash
kubectl apply -f limitrange.yaml
kubectl -n res-3 create quota res-3-quota \
  --hard=pods=5,requests.cpu=2,requests.memory=2Gi,limits.cpu=4,limits.memory=4Gi

kubectl -n res-3 run defaults-test --image=nginx:1.25-alpine
kubectl -n res-3 get pod defaults-test -o jsonpath='{.spec.containers[0].resources}'; echo

kubectl -n res-3 run too-big --image=nginx:1.25-alpine --dry-run=client -o yaml > too-big.yaml
#   add resources.limits.cpu: "2"
kubectl apply -f too-big.yaml 2> /opt/ckad/res-3/rejected.txt
cat /opt/ckad/res-3/rejected.txt
# Error from server (Forbidden): … maximum cpu usage per Container is 1, but limit is 2
```

Notes
- LimitRange defaults are applied by an admission controller **at Pod creation** – existing Pods do not change.
- `kubectl describe limitrange` / `kubectl describe quota` show everything at a glance.
- `2>` redirects stderr (where kubectl prints errors) into the file.
