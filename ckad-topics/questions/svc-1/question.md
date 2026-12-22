# svc-1 — Service has no endpoints: fix the Service selector

**Namespace:** `svc-1`

Clients cannot reach Service `orders-svc`. Deployment `orders` is running with 3 replicas.

## Task

1. Find out why `orders-svc` does not forward traffic.
2. Fix the **Service** (do not modify the Deployment) so that it has **3 endpoints** and serves the Pods of `orders`.
3. Verify from a temporary Pod that `http://orders-svc` responds.
