# Solution — svc-3

```bash
kubectl -n svc-3 get deploy inventory -o jsonpath='{.spec.template.spec.containers[0].ports}'; echo
#   http → 8080, metrics → 9100
kubectl -n svc-3 get svc -o wide
kubectl -n svc-3 describe svc inventory-svc       # TargetPort 9090 – nothing listens there
kubectl -n svc-3 describe svc inventory-metrics   # TargetPort "metric" – no container port with that name
kubectl -n svc-3 get endpointslices               # inventory-metrics has no endpoints at all
```

```bash
kubectl -n svc-3 patch svc inventory-svc --type=json \
  -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":8080}]'     # or "http"
kubectl -n svc-3 patch svc inventory-metrics --type=json \
  -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":"metrics"}]' # or 9100
```

```bash
kubectl -n svc-3 run tmp --rm -i --image=busybox:1.36 --restart=Never -- sh -c \
  'wget -qO- inventory-svc:80; wget -qO- inventory-metrics:9100'
```

| Field | Meaning |
|---|---|
| `port` | port of the Service (ClusterIP:port) – what clients use |
| `targetPort` | port **on the Pod** (number or **container port name**) |
| `nodePort` | port on every node (NodePort/LoadBalancer only) |

- Wrong `targetPort` **number** → endpoints exist but connections are refused.
- Wrong `targetPort` **name** → no endpoints at all (the name cannot be resolved on the Pod).
