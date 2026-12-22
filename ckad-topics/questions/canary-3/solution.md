# Solution — canary-3

The Pods differ only in `track` – make the Service require `track=stable`:

```bash
kubectl -n canary-3 get pods --show-labels
kubectl -n canary-3 patch svc shop-svc -p '{"spec":{"selector":{"app":"shop","track":"stable"}}}'
kubectl -n canary-3 get endpointslices -l kubernetes.io/service-name=shop-svc -o wide   # 3 endpoints
kubectl -n canary-3 run tmp --rm -i --image=busybox:1.36 --restart=Never -- \
  sh -c 'for i in $(seq 10); do wget -qO- shop-svc; done'
```

Other ways and why they are not allowed here:
- `kubectl scale deploy shop-canary --replicas=0` – modifies the canary (and stops it).
- Relabelling the canary **Pod** directly (`kubectl label pod … app-`) – the ReplicaSet would no longer own it
  and would create a new Pod with the original labels → back in rotation.
- Changing the canary Pod template labels – would modify the Deployment.
