# Solution — rollout-3

```bash
kubectl -n rollout-3 edit deploy api
```

```yaml
spec:
  replicas: 4
  minReadySeconds: 5            # spec level, NOT inside strategy
  revisionHistoryLimit: 5       # spec level
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1               # number or percentage ("25%")
      maxUnavailable: 0
```

```bash
kubectl -n rollout-3 set image deploy/api nginx=nginx:1.25-alpine
kubectl -n rollout-3 rollout status deploy/api
```

For **Recreate** you must remove the `rollingUpdate` block (otherwise the API rejects it):

```bash
kubectl -n rollout-3 patch deploy legacy-batch --type=json \
  -p '[{"op":"replace","path":"/spec/strategy","value":{"type":"Recreate"}}]'
kubectl -n rollout-3 set image deploy/legacy-batch nginx=nginx:1.25-alpine
kubectl -n rollout-3 get pods -w        # all old pods terminate, then new ones start
```

`kubectl explain deploy.spec.strategy.rollingUpdate`
