# Solution — secret-4

Investigate:

```bash
kubectl -n secret-4 get pods                       # STATUS: CreateContainerConfigError
kubectl -n secret-4 describe pod -l app=inventory | grep -A3 Events
#   Error: secret "mysql-credentials" not found
kubectl -n secret-4 get secrets
kubectl -n secret-4 describe secret mysql-auth     # keys: Username, Password  (capital U / P!)
```

Two bugs: wrong Secret **name** (`mysql-credentials` → `mysql-auth`) and wrong **key case**
(`username` → `Username`, `password` → `Password`).

```bash
kubectl -n secret-4 edit deploy inventory
```

```yaml
        env:
        - name: DB_USERNAME
          valueFrom:
            secretKeyRef:
              name: mysql-auth
              key: Username
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: mysql-auth
              key: Password
```

```bash
kubectl -n secret-4 rollout status deploy inventory
kubectl -n secret-4 exec deploy/inventory -- printenv DB_USERNAME DB_PASSWORD
```

> After fixing the name only, the error changes to `couldn't find key username in Secret` – read the events again.
