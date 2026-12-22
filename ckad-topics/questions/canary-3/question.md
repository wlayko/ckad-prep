# canary-3 — Take a faulty canary out of rotation (without deleting it)

**Namespace:** `canary-3`

Service `shop-svc` load-balances over Deployments `shop-stable` (3 replicas, `track=stable`) and
`shop-canary` (1 replica, `track=canary`). The canary version `v2-broken` misbehaves.

## Task

1. Stop sending any traffic from `shop-svc` to the canary Pods.
2. **Do not** delete, scale, or modify Deployment `shop-canary` – it must keep running for debugging.
3. All stable Pods must remain endpoints of `shop-svc`.
