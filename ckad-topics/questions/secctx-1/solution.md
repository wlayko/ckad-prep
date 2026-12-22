# Solution — secctx-1

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: secure-app
  namespace: secctx-1
spec:
  securityContext:                 # POD level (applies to all containers / volumes)
    runAsUser: 1000
    runAsGroup: 3000
    fsGroup: 2000                  # pod-level only: group owner of mounted volumes
  volumes:
  - name: data
    emptyDir: {}
  containers:
  - name: secure-app
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:               # CONTAINER level
      allowPrivilegeEscalation: false
    volumeMounts:
    - name: data
      mountPath: /data
```

```bash
kubectl -n secctx-1 exec secure-app -- id          # uid=1000 gid=3000 groups=2000,3000
kubectl -n secctx-1 exec secure-app -- ls -ld /data
```

| Only Pod level | Both levels (container wins) | Only container level |
|---|---|---|
| `fsGroup`, `fsGroupChangePolicy`, `supplementalGroups`, `sysctls` | `runAsUser`, `runAsGroup`, `runAsNonRoot`, `seLinuxOptions`, `seccompProfile` | `capabilities`, `privileged`, `allowPrivilegeEscalation`, `readOnlyRootFilesystem` |

`kubectl explain pod.spec.securityContext` vs `kubectl explain pod.spec.containers.securityContext`
