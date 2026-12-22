# Solution — rbac-1

```bash
kubectl -n rbac-1 create serviceaccount pod-watcher
kubectl -n rbac-1 create role pod-reader --verb=get,list,watch --resource=pods
kubectl -n rbac-1 create rolebinding pod-watcher-binding --role=pod-reader --serviceaccount=rbac-1:pod-watcher

kubectl -n rbac-1 set serviceaccount deployment monitor pod-watcher
#   (or: kubectl edit deploy monitor → spec.template.spec.serviceAccountName: pod-watcher)

kubectl auth can-i list pods -n rbac-1 --as=system:serviceaccount:rbac-1:pod-watcher > /opt/ckad/rbac-1/can-list.txt
kubectl auth can-i delete pods -n rbac-1 --as=system:serviceaccount:rbac-1:pod-watcher   # no
kubectl auth can-i --list -n rbac-1 --as=system:serviceaccount:rbac-1:pod-watcher         # everything it can do
```

Equivalent YAML:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: pod-reader, namespace: rbac-1}
rules:
- apiGroups: [""]              # "" = core API group (pods, services, secrets, configmaps…)
  resources: ["pods"]
  verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: {name: pod-watcher-binding, namespace: rbac-1}
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: pod-reader
subjects:
- kind: ServiceAccount
  name: pod-watcher
  namespace: rbac-1
```

**Remember:** the `--serviceaccount` flag format is `<namespace>:<name>`; the `--as` user for a SA is
`system:serviceaccount:<namespace>:<name>`.
