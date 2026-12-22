# Solution — ingress-1

Imperative (fast):

```bash
kubectl -n ingress-1 create ingress web-ingress --class=nginx \
  --rule="web.ckad.local/*=web-svc:80"
#   "/*"  → path "/"  pathType Prefix
#   "/"   → path "/"  pathType Exact
```

YAML:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web-ingress
  namespace: ingress-1
spec:
  ingressClassName: nginx
  rules:
  - host: web.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix              # required: Prefix | Exact | ImplementationSpecific
        backend:
          service:
            name: web-svc
            port:
              number: 80              # or  name: http
```

```bash
kubectl -n ingress-1 describe ingress web-ingress     # Backends: web-svc:80 (10.x.x.x:80,…)
# with a controller installed:
curl -H "Host: web.ckad.local" http://<controller-ip-or-node:nodeport>/
```

`kubectl explain ingress.spec.rules.http.paths.backend.service`
