# Solution — ingress-2

```bash
kubectl -n ingress-2 get svc -o wide       # api-svc 8080/TCP (name http-api), shop-svc 80/TCP (name web)
kubectl -n ingress-2 create ingress store-ingress --class=nginx \
  --rule="store.ckad.local/api*=api-svc:8080" \
  --rule="store.ckad.local/shop/checkout=shop-svc:web" --dry-run=client -o yaml > ing.yaml
cat ing.yaml   # check: /api → Prefix, /shop/checkout → Exact, port.name: web
kubectl apply -f ing.yaml
```

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: store-ingress
  namespace: ingress-2
spec:
  ingressClassName: nginx
  rules:
  - host: store.ckad.local
    http:
      paths:
      - path: /api
        pathType: Prefix
        backend:
          service:
            name: api-svc
            port:
              number: 8080
      - path: /shop/checkout
        pathType: Exact
        backend:
          service:
            name: shop-svc
            port:
              name: web          # refers to the SERVICE port name, not the container port
```

- `Prefix` `/api` matches `/api`, `/api/`, `/api/v1` – but **not** `/apix`.
- `Exact` `/shop/checkout` matches only that path (not `/shop/checkout/`).
- `port.number` and `port.name` are mutually exclusive.
