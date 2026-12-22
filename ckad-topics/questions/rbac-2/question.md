# rbac-2 — Role with several API groups, subresources and resourceNames; bind to a user and a group

**Namespace:** `rbac-2`

## Task

1. Create a Role `release-manager` in namespace `rbac-2` that allows exactly:
   - `get`, `list`, `create`, `update`, `patch` on **deployments** (API group `apps`)
   - `update`, `patch` on the **deployments/scale** subresource
   - `get` on the **pods/log** subresource
   - `get` on the ConfigMap named **`release-config`** only (no other ConfigMaps)
2. Create a RoleBinding `release-manager-binding` that grants this Role to the **user** `jane`
   **and** to the **group** `release-team`.
3. Verify with `kubectl auth can-i` (use `--as` / `--as-group`).
