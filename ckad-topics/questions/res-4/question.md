# res-4 — Troubleshoot: OOMKilled and Pending Pods caused by resources

**Namespace:** `res-4`

Two Deployments in namespace `res-4` are unhealthy: `memory-hog` keeps restarting and `analytics` never starts.

## Task

1. Find the cause for each Deployment.
2. Fix `memory-hog`: memory request `128Mi`, memory limit `256Mi` (keep the command – the app needs ~150 MB).
3. Fix `analytics`: cpu request `100m`, cpu limit `200m`.
4. Both Deployments must be fully available with no restarting Pods.
