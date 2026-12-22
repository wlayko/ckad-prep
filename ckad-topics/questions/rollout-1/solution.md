# Solution — rollout-1

```bash
kubectl -n rollout-1 set image deployment/webapp nginx=nginx:1.25-alpine     # <container>=<image>
kubectl -n rollout-1 annotate deployment/webapp kubernetes.io/change-cause="upgrade to nginx 1.25" --overwrite
kubectl -n rollout-1 rollout status deployment/webapp
kubectl -n rollout-1 rollout history deployment/webapp > /opt/ckad/rollout-1/history.txt
cat /opt/ckad/rollout-1/history.txt
# REVISION  CHANGE-CAUSE
# 1         initial release nginx 1.24
# 2         upgrade to nginx 1.25
```

Rollout command family:

```bash
kubectl rollout status   deploy/webapp
kubectl rollout history  deploy/webapp [--revision=2]      # details of one revision
kubectl rollout undo     deploy/webapp [--to-revision=1]
kubectl rollout pause    deploy/webapp
kubectl rollout resume   deploy/webapp
kubectl rollout restart  deploy/webapp                     # new Pods, same spec (new revision)
```

`--record` is deprecated – set the `kubernetes.io/change-cause` annotation yourself.
