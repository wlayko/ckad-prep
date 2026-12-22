# Solution — canary-2

30 % of 10 Pods = **3** canary Pods → stable must drop to **7**.

```bash
kubectl -n canary-2 get deploy api-v1 -o yaml > v2.yaml
#   remove status/uid/resourceVersion/creationTimestamp/annotations,
#   rename to api-v2, replicas: 3, version: v2 in selector AND template labels, VERSION=v2
kubectl apply -f v2.yaml
kubectl -n canary-2 scale deploy api-v1 --replicas=7

kubectl -n canary-2 get pods -L version          # 7 × v1, 3 × v2
kubectl -n canary-2 get endpointslices -l kubernetes.io/service-name=api-svc
kubectl -n canary-2 run tmp --rm -i --image=busybox:1.36 --restart=Never -- \
  sh -c 'for i in $(seq 30); do wget -qO- api-svc; done' | cut -d' ' -f2 | sort | uniq -c
```

Shortcut to get a clean manifest:

```bash
kubectl -n canary-2 create deploy api-v2 --image=busybox:1.36 --replicas=3 --dry-run=client -o yaml
```
…then copy the command/env from api-v1. Do not forget that **`spec.selector` must match the template labels**,
and that `selector` of an existing Deployment is immutable (create a new one instead of editing api-v1's).
