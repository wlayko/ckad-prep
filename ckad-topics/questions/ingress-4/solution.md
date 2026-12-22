# Solution — ingress-4

```bash
kubectl -n ingress-4 create secret tls ckad-tls --cert=/opt/ckad/ingress-4/tls.crt --key=/opt/ckad/ingress-4/tls.key

kubectl -n ingress-4 create ingress portal --class=nginx \
  --rule="www.ckad.local/*=main-svc:80,tls=ckad-tls" \
  --rule="docs.ckad.local/*=docs-svc:80,tls=ckad-tls" \
  --default-backend=fallback-svc:80 \
  --annotation=nginx.ingress.kubernetes.io/ssl-redirect=true
```

YAML:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: portal
  namespace: ingress-4
  annotations:
    nginx.ingress.kubernetes.io/ssl-redirect: "true"     # annotation values are always strings
spec:
  ingressClassName: nginx
  defaultBackend:
    service:
      name: fallback-svc
      port:
        number: 80
  tls:
  - hosts:
    - www.ckad.local
    - docs.ckad.local
    secretName: ckad-tls
  rules:
  - host: www.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service: {name: main-svc, port: {number: 80}}
  - host: docs.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service: {name: docs-svc, port: {number: 80}}
```

`kubectl explain ingress.spec.tls`, `kubectl explain ingress.spec.defaultBackend`
