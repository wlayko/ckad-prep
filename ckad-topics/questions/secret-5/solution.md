# Solution — secret-5

```bash
# 1. decode
kubectl -n secret-5 get secret legacy-app-secret -o jsonpath='{.data.api-token}' | base64 -d > /opt/ckad/secret-5/token.txt
cat /opt/ckad/secret-5/token.txt
#   keys with dots need escaping in jsonpath:  '{.data.tls\.crt}'
```

```yaml
# 2. /opt/ckad/secret-5/secret-v2.yaml
apiVersion: v1
kind: Secret
metadata:
  name: app-secret-v2
  namespace: secret-5
type: Opaque
stringData:                     # plain text – the API server base64-encodes it into .data
  api-token: tok-91be22f0c4d7
  environment: staging
```

```bash
kubectl apply -f /opt/ckad/secret-5/secret-v2.yaml
kubectl -n secret-5 get secret app-secret-v2 -o yaml     # shows .data (base64), never stringData
```

```yaml
# 3. pod
apiVersion: v1
kind: Pod
metadata:
  name: token-checker
  namespace: secret-5
spec:
  containers:
  - name: token-checker
    image: busybox:1.36
    command: ["sleep", "3600"]
    env:
    - name: TOKEN
      valueFrom:
        secretKeyRef: {name: app-secret-v2, key: api-token}
    - name: ENVIRONMENT
      valueFrom:
        secretKeyRef: {name: app-secret-v2, key: environment}
```

**Tips**
- `data:` values must be base64 (`echo -n 'value' | base64` – note `-n`, otherwise a newline is encoded).
- `stringData:` takes plain text and wins over `data:` for the same key.
- `kubectl create secret generic x --from-literal=... --dry-run=client -o yaml` is the fastest way to get a correct manifest.
