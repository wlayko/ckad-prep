# rbac-1 — ServiceAccount + Role + RoleBinding, used by a Deployment

**Namespace:** `rbac-1`

Deployment `monitor` exists in namespace `rbac-1` and currently uses the `default` ServiceAccount.

## Task

1. Create a ServiceAccount `pod-watcher`.
2. Create a Role `pod-reader` that allows `get`, `list` and `watch` on `pods`.
3. Bind the Role to the ServiceAccount with a RoleBinding named `pod-watcher-binding`.
4. Update Deployment `monitor` to run with ServiceAccount `pod-watcher`.
5. Verify with `kubectl auth can-i` whether `pod-watcher` can **list pods** in `rbac-1`, and write only the
   answer (`yes` or `no`) to `/opt/ckad/rbac-1/can-list.txt`.
