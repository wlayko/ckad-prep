# Solution — ingress-3

Work from the Ingress backwards to the Pods:

```bash
kubectl -n ingress-3 describe ingress blog-ingress   # Backend blog-svc:80 (<error: services "blog-svc" not found>)
kubectl -n ingress-3 get svc                         # blog-service 8080/TCP
kubectl -n ingress-3 get endpointslices              # blog-service has NO endpoints
kubectl -n ingress-3 get svc blog-service -o jsonpath='{.spec.selector}'; echo   # app=blog-app
kubectl -n ingress-3 get pods --show-labels          # app=blog
```

Three problems: wrong Service name, wrong Service port, wrong selector in the Service.

```bash
kubectl -n ingress-3 patch svc blog-service -p '{"spec":{"selector":{"app":"blog"}}}'
kubectl -n ingress-3 edit ingress blog-ingress
#   backend.service.name: blog-service
#   backend.service.port.number: 8080
kubectl -n ingress-3 run tmp --rm -it --image=busybox:1.36 --restart=Never -- wget -qO- http://blog-service:8080
```

> `kubectl patch` with a JSON merge on `selector` **merges** keys. Here the key (`app`) is the same, so it is replaced.
> If the wrong selector had another key, use `kubectl edit` or `--type=json`.

Old `networking.k8s.io/v1beta1` → `v1` changes in `blog-admin.yaml`:

```yaml
apiVersion: networking.k8s.io/v1          # v1beta1 was removed in 1.22
kind: Ingress
metadata:
  name: blog-admin
  namespace: ingress-3
spec:
  ingressClassName: nginx
  rules:
  - host: admin.blog.ckad.local
    http:
      paths:
      - path: /admin
        pathType: Prefix                  # mandatory in v1
        backend:
          service:                        # serviceName/servicePort → service.name / service.port.number
            name: blog-service
            port:
              number: 8080
```

```bash
kubectl apply -f /opt/ckad/ingress-3/blog-admin.yaml
```

Checklist for Ingress troubleshooting: host · path · pathType · service **name** · service **port** · namespace
(the Ingress must be in the same namespace as the Service) · does the Service have endpoints?
