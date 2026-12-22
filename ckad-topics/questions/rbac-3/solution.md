# Solution — rbac-3

```bash
kubectl -n rbac-3 logs deploy/log-shipper --tail=3        # HTTP 403
kubectl -n rbac-3 get role log-reader -o yaml
kubectl -n rbac-3 get rolebinding log-reader-binding -o yaml
kubectl auth can-i list pods -n rbac-3 --as=system:serviceaccount:rbac-3:log-shipper   # no
```

Mistakes:

| Object | Wrong | Right |
|---|---|---|
| Role | `apiGroups: ["apps"]` | `[""]` (pods are in the core group) |
| Role | `resources: ["pod"]` | `["pods", "pods/log"]` (plural!) |
| Role | `verbs: ["get"]` | `["get", "list"]` |
| RoleBinding | SA name `log-shiper` | `log-shipper` |
| RoleBinding | SA namespace `default` | `rbac-3` |

```bash
kubectl -n rbac-3 edit role log-reader
```

```yaml
rules:
- apiGroups: [""]
  resources: ["pods", "pods/log"]
  verbs: ["get", "list"]
```

(`list` on `pods/log` is harmless – the subresource only supports `get`. If you want to be strict, use two rules.)

```bash
kubectl -n rbac-3 edit rolebinding log-reader-binding
```

```yaml
subjects:
- kind: ServiceAccount
  name: log-shipper
  namespace: rbac-3
```

> `roleRef` is immutable – if a RoleBinding points to the wrong Role you must delete and recreate it.
> `subjects` can be edited.

```bash
kubectl auth can-i list pods -n rbac-3 --as=system:serviceaccount:rbac-3:log-shipper   # yes
kubectl -n rbac-3 logs deploy/log-shipper --tail=3                                     # HTTP 200
```
