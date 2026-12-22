# init-2 — Troubleshoot: Pods stuck in Init (waiting for a dependency)

**Namespace:** `init-2`

The Pods of Deployment `orders-app` never leave the `Init` state. Deployment `orders-db` is running.

## Task

1. Find out what the init container of `orders-app` is waiting for (look at its logs).
2. Fix the problem **without modifying Deployment `orders-app`**. (Hint: the database Pods listen on TCP 5432.)
3. All `orders-app` replicas must become Ready.
