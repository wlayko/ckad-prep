# Solution — svc-4

`kubectl expose` cannot set two named targetPorts – write YAML:

```yaml
apiVersion: v1
kind: Service
metadata:
  name: cache-svc
  namespace: svc-4
spec:
  type: ClusterIP
  selector:
    app: cache
  ports:
  - name: http                 # names are mandatory when a Service has more than one port
    port: 80
    targetPort: http           # container port NAME
  - name: metrics
    port: 9090
    targetPort: metrics
---
apiVersion: v1
kind: Service
metadata:
  name: cache-headless
  namespace: svc-4
spec:
  clusterIP: None              # headless: no virtual IP, DNS returns the Pod IPs
  selector:
    app: cache
  ports:
  - port: 8080
    targetPort: 8080
```

Headless imperative: `kubectl -n svc-4 create service clusterip cache-headless --clusterip=None --tcp=8080:8080`
(then fix the selector – `create service` sets `app=cache-headless`).

```bash
kubectl -n svc-4 get endpointslices -l kubernetes.io/service-name=cache-svc \
  -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}' > /opt/ckad/svc-4/endpoints.txt
#   or: kubectl -n svc-4 get endpoints cache-svc -o jsonpath='{.subsets[*].addresses[*].ip}' | tr ' ' '\n'

kubectl -n svc-4 run tmp --rm -i --image=busybox:1.36 --restart=Never -- nslookup cache-headless   # 3 Pod IPs
kubectl -n svc-4 run tmp --rm -i --image=busybox:1.36 --restart=Never -- nslookup cache-svc        # 1 ClusterIP
```
