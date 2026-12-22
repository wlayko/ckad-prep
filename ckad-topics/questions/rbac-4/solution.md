# Solution — rbac-4

```bash
kubectl create clusterrole node-namespace-reader --verb=get,list,watch --resource=nodes,namespaces

kubectl create clusterrolebinding auditor-node-ns-reader \
  --clusterrole=node-namespace-reader --serviceaccount=rbac-4:auditor

# RoleBinding (namespaced!) that references a ClusterRole → permissions only in that namespace
kubectl -n rbac-4-apps create rolebinding auditor-view --clusterrole=view --serviceaccount=rbac-4:auditor
```

```bash
A=system:serviceaccount:rbac-4:auditor
kubectl auth can-i list nodes --as=$A                       # yes
kubectl auth can-i list pods -n rbac-4-apps --as=$A         # yes
kubectl auth can-i list pods -n default --as=$A             # no
kubectl auth can-i get secrets -n rbac-4-apps --as=$A       # no – 'view' does not include secrets
```

| Want | Use |
|---|---|
| permissions in one namespace, defined once for that namespace | Role + RoleBinding |
| reusable permission set, granted per namespace | ClusterRole + **RoleBinding** |
| cluster-scoped resources (nodes, PVs, namespaces) or all namespaces | ClusterRole + **ClusterRoleBinding** |

Built-in ClusterRoles: `view`, `edit`, `admin`, `cluster-admin`.
