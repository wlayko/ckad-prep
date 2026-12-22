# Solution — res-2

```bash
kubectl -n res-2 get deploy worker                  # 0/4
kubectl -n res-2 describe rs -l app=worker | grep -i forbidden
#   pods "worker-…" is forbidden: failed quota: team-quota: must specify limits.cpu, limits.memory, requests.cpu, requests.memory
kubectl -n res-2 describe quota team-quota
#   requests.cpu 1   requests.memory 1Gi   limits.cpu 2   limits.memory 2Gi   pods 6
```

¼ of each: requests `250m` / `256Mi`, limits `500m` / `512Mi`.

```bash
kubectl -n res-2 set resources deploy worker -c worker \
  --requests=cpu=250m,memory=256Mi --limits=cpu=500m,memory=512Mi
kubectl -n res-2 rollout status deploy worker
kubectl -n res-2 describe quota team-quota          # Used == Hard
```

Notes
- With a quota on cpu/memory, **every** new Pod must declare those resources (or get them from a LimitRange).
- Quota is checked at Pod creation – a ReplicaSet keeps retrying, so Pods appear once the spec fits.
- During a rolling update, extra (surge) Pods also count against the quota. If the rollout gets stuck at the
  limit, scale down temporarily or use `maxSurge: 0`.
