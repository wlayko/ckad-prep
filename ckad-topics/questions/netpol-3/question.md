# netpol-3 — The policies are correct: fix the Pod labels

**Namespace:** `netpol-3`

Namespace `netpol-3` is locked down by several existing NetworkPolicies. Pods `web`, `storage` and `db`
are served by Services `web-svc`, `storage-svc` and `db-svc` (all port 80).

## Task

Pod `newpod` must be able to connect to **`web`** and **`storage`** on port 80, but **not** to `db`.

- Only change the **labels of Pod `newpod`**.
- Do **not** modify or create NetworkPolicies, and do not change other Pods.
