# Solution — svc-2

```bash
kubectl -n svc-2 get svc payments-svc -o jsonpath='{.spec.selector}'; echo   # app=payments, env=prod
kubectl -n svc-2 get pods --show-labels
#  payments-xxx      app=payments,env=production   ← wrong value
#  legacy-payments   app=payments,env=prod         ← matches, but must not
kubectl -n svc-2 get endpointslices -l kubernetes.io/service-name=payments-svc -o wide
```

1. Fix the Deployment's **Pod template** labels (not the selector – `spec.selector` is immutable and
   only needs `app=payments`):

```bash
kubectl -n svc-2 edit deploy payments
#   spec.template.metadata.labels.env: prod
kubectl -n svc-2 rollout status deploy payments
```

2. Take the legacy Pod out of the Service by changing/removing a label it matches on:

```bash
kubectl -n svc-2 label pod legacy-payments env-          # remove label env
#   or: kubectl -n svc-2 label pod legacy-payments env=retired --overwrite
```

3. Verify:

```bash
kubectl -n svc-2 get endpointslices -l kubernetes.io/service-name=payments-svc -o jsonpath='{.items[*].endpoints[*].targetRef.name}'; echo
kubectl -n svc-2 run tmp --rm -i --image=busybox:1.36 --restart=Never -- sh -c 'for i in 1 2 3 4; do wget -qO- payments-svc:8080; done'
```

> Labelling a running Pod changes Service membership immediately – useful to take a Pod out of rotation for debugging.
> (If the Pod belonged to a ReplicaSet and you removed a selector label, the ReplicaSet would create a replacement.)
