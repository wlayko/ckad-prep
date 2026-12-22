# Solution — init-2

```bash
kubectl -n init-2 get pods                                 # orders-app-…  Init:0/1
kubectl -n init-2 logs deploy/orders-app -c wait-for-db    # waiting for service orders-db-svc ...
kubectl -n init-2 get svc                                  # nothing
kubectl -n init-2 get deploy orders-db -o jsonpath='{.spec.selector.matchLabels}'; echo
```

Create the missing Service with exactly the expected name and port:

```bash
kubectl -n init-2 expose deployment orders-db --name=orders-db-svc --port=5432 --target-port=5432
kubectl -n init-2 get endpointslices -l kubernetes.io/service-name=orders-db-svc
kubectl -n init-2 logs deploy/orders-app -c wait-for-db -f        # database reachable
kubectl -n init-2 get pods -w
```

> The init container retries in a loop, so the Pods continue by themselves once the Service works – no restart needed.
> Logs of an init container: `kubectl logs <pod> -c <init-container-name>`.
