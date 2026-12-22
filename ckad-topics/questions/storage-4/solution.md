# Solution — storage-4

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web-logger
  namespace: storage-4
spec:
  volumes:
  - name: html
    emptyDir: {}
  - name: conf
    configMap:
      name: nginx-conf
  containers:
  - name: content
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date > /work/index.html; sleep 5; done"]
    volumeMounts:
    - name: html
      mountPath: /work
  - name: web
    image: nginx:1.25-alpine
    volumeMounts:
    - name: html
      mountPath: /usr/share/nginx/html
      readOnly: true
    - name: conf
      mountPath: /etc/nginx/conf.d/default.conf   # a FILE path
      subPath: default.conf                        # the key inside the volume
```

```bash
kubectl apply -f web-logger.yaml
IP=$(kubectl -n storage-4 get pod web-logger -o jsonpath='{.status.podIP}')
kubectl -n storage-4 run tmp --rm -i --image=busybox:1.36 --restart=Never -- wget -qO- $IP:8080
```

Notes
- Without `subPath`, mounting at `/etc/nginx/conf.d` **replaces the whole directory** with the volume contents.
- `subPath` mounts are **not** updated when the ConfigMap changes (normal ConfigMap mounts are).
- Same volume, different mount paths in different containers = the classic sidecar pattern.
