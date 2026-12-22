# Solution — svc-1

```bash
kubectl -n svc-1 get endpointslices -l kubernetes.io/service-name=orders-svc   # ENDPOINTS <unset>
kubectl -n svc-1 get svc orders-svc -o wide       # SELECTOR app=order,tier=backend
kubectl -n svc-1 get pods --show-labels           # app=orders,tier=backend
kubectl -n svc-1 get pods -l app=order,tier=backend     # "No resources found" → selector is wrong
```

```bash
kubectl -n svc-1 edit svc orders-svc        # spec.selector.app: orders
kubectl -n svc-1 get endpoints orders-svc   # 3 IPs  (Endpoints API is deprecated but still works)
kubectl -n svc-1 run tmp --rm -i --image=busybox:1.36 --restart=Never -- wget -qO- -T 3 http://orders-svc
```

**Rule:** _every_ key/value in the Service selector must be present on the Pod. Extra Pod labels are fine.
A Service with a selector but no endpoints → compare `svc .spec.selector` with `pods --show-labels`.
