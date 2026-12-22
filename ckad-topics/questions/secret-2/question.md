# secret-2 — envFrom: load every key of a Secret (with a prefix)

**Namespace:** `secret-2`

The file `/opt/ckad/secret-2/app.env` contains `KEY=value` lines. Deployment `payment-api` already exists.

## Task

1. Create a Secret named `payment-config` in namespace `secret-2` from `/opt/ckad/secret-2/app.env`
   so that **each line becomes its own key** (`API_KEY`, `API_ENDPOINT`, `LOG_LEVEL`).
2. Update Deployment `payment-api` so that **all** keys of the Secret are injected as environment
   variables into container `api`, each prefixed with `PAY_` (e.g. `PAY_API_KEY`).
3. Make sure the rollout finishes and all replicas are available.
