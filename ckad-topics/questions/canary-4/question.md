# canary-4 — Promote a successful canary

**Namespace:** `canary-4`

Service `checkout-svc` (selector `app=checkout`) serves Deployments `checkout-stable` (3 replicas, `VERSION=v1`)
and `checkout-canary` (1 replica, `VERSION=v2`). The canary is healthy.

## Task

Promote v2:

1. Update `checkout-stable` to `VERSION=v2` (rolling update) and scale it to **4** replicas.
2. Delete Deployment `checkout-canary`.
3. Afterwards `checkout-svc` must have **4** endpoints, all answering with v2.
