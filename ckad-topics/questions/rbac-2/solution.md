# Solution — rbac-2

Several rules with different API groups / resourceNames → write YAML
(start from `kubectl create role … --dry-run=client -o yaml` and extend).

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: release-manager
  namespace: rbac-2
rules:
- apiGroups: ["apps"]
  resources: ["deployments"]
  verbs: ["get", "list", "create", "update", "patch"]
- apiGroups: ["apps"]
  resources: ["deployments/scale"]          # subresource = resource/subresource
  verbs: ["update", "patch"]
- apiGroups: [""]
  resources: ["pods/log"]
  verbs: ["get"]
- apiGroups: [""]
  resources: ["configmaps"]
  resourceNames: ["release-config"]         # only this object (does not work with list/create)
  verbs: ["get"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: release-manager-binding
  namespace: rbac-2
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: release-manager
subjects:
- apiGroup: rbac.authorization.k8s.io
  kind: User
  name: jane
- apiGroup: rbac.authorization.k8s.io
  kind: Group
  name: release-team
```

Imperative binding: `kubectl -n rbac-2 create rolebinding release-manager-binding --role=release-manager --user=jane --group=release-team`

```bash
kubectl auth can-i create deployments -n rbac-2 --as=jane                        # yes
kubectl auth can-i update deployments --subresource=scale -n rbac-2 --as=jane    # yes
kubectl auth can-i get pods --subresource=log -n rbac-2 --as=jane                # yes
kubectl auth can-i get configmap/release-config -n rbac-2 --as=jane              # yes
kubectl auth can-i get configmap/other-config  -n rbac-2 --as=jane               # no
kubectl auth can-i create deployments -n rbac-2 --as=bob --as-group=release-team # yes
```

`kubectl api-resources -o wide` shows each resource's API group and supported verbs.
