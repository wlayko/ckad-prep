# Solution — secctx-4

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: multi-sec
  namespace: secctx-4
spec:
  securityContext:
    runAsUser: 1000
    runAsNonRoot: true
    seccompProfile:
      type: RuntimeDefault
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:
      allowPrivilegeEscalation: false
  - name: sidecar
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:
      runAsUser: 2000          # container value overrides the pod value
      runAsGroup: 2500
      allowPrivilegeEscalation: false
```

```bash
kubectl -n secctx-4 exec multi-sec -c app     -- id     # uid=1000
kubectl -n secctx-4 exec multi-sec -c sidecar -- id     # uid=2000 gid=2500
```

`runAsNonRoot: true` only **checks** the user – the Pod still needs a non-zero UID from the image
(`USER`) or from `runAsUser`, otherwise the container fails with `CreateContainerConfigError`.
