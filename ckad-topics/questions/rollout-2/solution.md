# Solution — rollout-2

```bash
kubectl -n rollout-2 rollout status deploy/checkout --timeout=10s   # "exceeded its progress deadline"
kubectl -n rollout-2 get pods                                       # ImagePullBackOff on the new pods
kubectl -n rollout-2 describe pod <new-pod> | tail                   # image nginx:1.25-alpine-hotfix not found

kubectl -n rollout-2 rollout history deploy/checkout
# REVISION  CHANGE-CAUSE
# 1         release 1.0
# 2         release 2.0
# 3         release 3.0
# 4         release 4.0 hotfix
kubectl -n rollout-2 rollout history deploy/checkout --revision=2    # shows image nginx:1.24-alpine

kubectl -n rollout-2 rollout undo deploy/checkout --to-revision=2
echo 2 > /opt/ckad/rollout-2/revision.txt
kubectl -n rollout-2 rollout status deploy/checkout
kubectl -n rollout-2 rollout history deploy/checkout                 # 1,3,4,5 – revision 2 became 5
```

Notes
- `rollout undo` without `--to-revision` goes back **one** revision (here to 3 / release 3.0 – wrong answer).
- A rollback creates a **new** revision number; the old number disappears from the history.
- Old ReplicaSets are kept according to `spec.revisionHistoryLimit` (default 10).
