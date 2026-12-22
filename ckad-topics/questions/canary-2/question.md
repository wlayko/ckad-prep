# canary-2 — Canary by replica ratio with a fixed Pod budget

**Namespace:** `canary-2`

Deployment `api-v1` (10 replicas, labels `app=api,version=v1`) is exposed by Service `api-svc` (selector `app=api`).

## Task

Roll out a canary `api-v2` so that:

- about **30 %** of requests to `api-svc` go to v2 and 70 % to v1
- the **total** number of Pods of both Deployments together is exactly **10**
- `api-v2` has labels `app=api,version=v2`, env `VERSION=v2`, everything else like `api-v1`
- Service `api-svc` must **not** be modified
