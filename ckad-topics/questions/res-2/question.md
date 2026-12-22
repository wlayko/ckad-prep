# res-2 — ResourceQuota: make a Deployment fit the namespace quota

**Namespace:** `res-2`

Deployment `worker` (4 replicas) in namespace `res-2` has no running Pods. The namespace has a ResourceQuota.

## Task

1. Inspect the ResourceQuota `team-quota`.
2. Set requests and limits on container `worker` so that **all 4 replicas** fit exactly into the quota:
   - each container's **requests** = ¼ of the quota's `requests.cpu` / `requests.memory`
   - each container's **limits** = ¼ of the quota's `limits.cpu` / `limits.memory`
3. All 4 replicas must be running.
