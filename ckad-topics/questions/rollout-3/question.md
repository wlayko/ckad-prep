# rollout-3 — Tune the update strategy: RollingUpdate parameters and Recreate

**Namespace:** `rollout-3`

Deployments `api` (4 replicas) and `legacy-batch` (2 replicas) run `nginx:1.24-alpine`.

## Task

1. Configure Deployment `api` so that during updates:
   - at most **1** extra Pod is created above the desired count
   - **no** Pod is unavailable at any time
   - a new Pod must be ready for **5 seconds** before it counts as available
   - only the last **5** old ReplicaSets are kept

   Then update `api` to `nginx:1.25-alpine`.
2. Change Deployment `legacy-batch` so that **all old Pods are killed before new ones are created**,
   then update it to `nginx:1.25-alpine`.
