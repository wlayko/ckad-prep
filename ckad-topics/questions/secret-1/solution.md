# Solution — secret-1

```bash
kubectl -n secret-1 create secret generic db-credentials \
  --from-literal=DB_USER=appadmin \
  --from-literal=DB_PASSWORD=S3cr3t-Pa55

kubectl -n secret-1 run api-server --image=nginx:1.25-alpine --dry-run=client -o yaml > api-server.yaml
```

Edit `api-server.yaml` and add `env` to the container:

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: api-server
  namespace: secret-1
spec:
  containers:
  - name: api-server
    image: nginx:1.25-alpine
    env:
    - name: DATABASE_USER            # name of the env var inside the container
      valueFrom:
        secretKeyRef:
          name: db-credentials       # Secret name
          key: DB_USER               # key inside the Secret (case-sensitive)
    - name: DATABASE_PASSWORD
      valueFrom:
        secretKeyRef:
          name: db-credentials
          key: DB_PASSWORD
```

```bash
kubectl apply -f api-server.yaml
kubectl -n secret-1 exec api-server -- printenv | grep DATABASE_
kubectl -n secret-1 get secret db-credentials -o jsonpath='{.data.DB_USER}' | base64 -d; echo
```

**Tips**
- `kubectl explain pod.spec.containers.env.valueFrom.secretKeyRef`
- A wrong Secret name/key leaves the Pod in `CreateContainerConfigError` → `kubectl describe pod` shows why.
- Env vars are read only at container start: if you change the Secret later, restart the Pod.
