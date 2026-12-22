# Solution — rollout-4

```bash
kubectl -n rollout-4 rollout pause deploy/frontend

kubectl -n rollout-4 set image deploy/frontend nginx=nginx:1.25-alpine
kubectl -n rollout-4 set env deploy/frontend FEATURE_FLAG=new-ui
kubectl -n rollout-4 set resources deploy/frontend -c nginx --requests=cpu=50m,memory=64Mi

kubectl -n rollout-4 rollout resume deploy/frontend
kubectl -n rollout-4 rollout status deploy/frontend
kubectl -n rollout-4 rollout history deploy/frontend     # revisions 1 and 2 only
```

Without pausing, every `set …` command would trigger its own rollout → revisions 2, 3, 4.
(`kubectl edit` with all three changes in one save also gives one revision – pausing is the tool when
the changes come from several commands.)

> If you forget `rollout resume`, the Deployment stays paused: no new Pods, and `rollout status` waits forever.
