# Solution — rbac-5

```bash
kubectl -n rbac-5 logs deploy/metrics-agent --tail=2     # 403 for pods and services
kubectl -n rbac-5 describe role role-a role-b role-c
```

- `role-a`: pods only → services would still be 403
- `role-b`: get/list/watch on pods, services, endpoints → **enough, and read-only**
- `role-c`: `*` on `*` → works, but far too broad

```bash
kubectl -n rbac-5 create rolebinding metrics-agent-binding --role=role-b --serviceaccount=rbac-5:metrics-agent

# the Deployment still uses the 'default' SA – switch it
kubectl -n rbac-5 set serviceaccount deploy metrics-agent metrics-agent
kubectl -n rbac-5 rollout status deploy metrics-agent

kubectl auth can-i list services -n rbac-5 --as=system:serviceaccount:rbac-5:metrics-agent   # yes
kubectl -n rbac-5 logs deploy/metrics-agent --tail=1     # pods -> HTTP 200 | services -> HTTP 200
```

> Quick way to compare Roles: `kubectl -n rbac-5 get roles -o yaml | grep -A8 rules`
> Find which subjects can do something (if the kubectl-who-can plugin is missing, read the bindings):
> `kubectl -n rbac-5 get rolebindings -o wide`
