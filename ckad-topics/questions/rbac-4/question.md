# rbac-4 — ClusterRole: ClusterRoleBinding vs. RoleBinding to a ClusterRole

**Namespaces:** `rbac-4`, `rbac-4-apps`

ServiceAccount `auditor` exists in namespace `rbac-4`.

## Task

1. Create a ClusterRole `node-namespace-reader` that allows `get`, `list`, `watch` on `nodes` and `namespaces`.
2. Grant it to ServiceAccount `rbac-4/auditor` **cluster-wide** with a ClusterRoleBinding `auditor-node-ns-reader`.
3. Give `auditor` read-only access to namespace **`rbac-4-apps` only**, using the built-in ClusterRole
   `view`. Name the binding `auditor-view`.
   The SA must **not** get `view` permissions in any other namespace.
