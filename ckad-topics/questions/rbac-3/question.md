# rbac-3 — Troubleshoot: fix a broken Role and RoleBinding

**Namespace:** `rbac-3`

Deployment `log-shipper` (ServiceAccount `log-shipper`) calls the Kubernetes API to list pods and read pod logs,
but its logs show `HTTP 403`. A Role `log-reader` and a RoleBinding `log-reader-binding` were created for it,
but they contain mistakes.

## Task

1. Fix the **existing** Role `log-reader` and RoleBinding `log-reader-binding` (keep their names) so that
   ServiceAccount `log-shipper` can `get` and `list` **pods** and `get` **pods/log** in namespace `rbac-3`.
2. Do not grant any additional permissions.
3. Confirm that the Deployment's logs now show `HTTP 200`.
