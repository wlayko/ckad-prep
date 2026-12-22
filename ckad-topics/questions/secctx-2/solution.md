# Solution — secctx-2

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: net-tools
  namespace: secctx-2
spec:
  volumes:
  - name: tmp
    emptyDir: {}
  containers:
  - name: tools
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:               # capabilities exist ONLY at container level
      privileged: false
      readOnlyRootFilesystem: true
      capabilities:
        drop: ["ALL"]
        add: ["NET_ADMIN", "SYS_TIME"]    # without the CAP_ prefix
    volumeMounts:
    - name: tmp
      mountPath: /tmp
```

```bash
kubectl -n secctx-2 exec net-tools -- touch /x           # Read-only file system
kubectl -n secctx-2 exec net-tools -- touch /tmp/x       # ok
kubectl -n secctx-2 exec net-tools -- grep Cap /proc/1/status
```

> When editing YAML, check that the container has only **one** `securityContext:` key. With a duplicate
> key, kubectl either rejects the file or a later (empty) block hides the one you wrote.
