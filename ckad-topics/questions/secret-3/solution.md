# Solution — secret-3

```bash
kubectl -n secret-3 create secret generic app-files \
  --from-file=/opt/ckad/secret-3/credentials.json \
  --from-file=ca.crt=/opt/ckad/secret-3/ca.pem          # <key>=<file> renames the key

kubectl -n secret-3 run file-consumer --image=busybox:1.36 --dry-run=client -o yaml -- sleep 3600 > pod.yaml
```

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: file-consumer
  namespace: secret-3
spec:
  volumes:
  - name: secret-vol
    secret:
      secretName: app-files
      defaultMode: 0400          # octal in YAML (= 256 decimal; the API shows 256)
      items:                     # with items, ONLY the listed keys are projected
      - key: credentials.json
        path: creds/app.json
      - key: ca.crt
        path: ca.crt
  containers:
  - name: file-consumer
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: secret-vol           # must match the volume name
      mountPath: /etc/app/secrets
      readOnly: true
```

```bash
kubectl apply -f pod.yaml
kubectl -n secret-3 exec file-consumer -- ls -lR /etc/app/secrets/
kubectl -n secret-3 exec file-consumer -- cat /etc/app/secrets/creds/app.json
```

**Tips**
- `kubectl explain pod.spec.volumes.secret` – `items`, `defaultMode`, `optional`.
- Volume = Pod level (`spec.volumes`), mount = container level (`volumeMounts`).
- Secret files are symlinks: use `stat -L` to see the real mode.
- Mounted Secrets are updated automatically (env vars are not) – unless you use `subPath`.
