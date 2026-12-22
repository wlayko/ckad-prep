# Solution — secctx-5

```bash
kubectl -n secctx-5 get pods                       # CreateContainerConfigError
kubectl -n secctx-5 describe pod -l app=reporter | grep -i error
#   Error: container has runAsNonRoot and image will run as root
```

The busybox image has no `USER`, so it would run as UID 0 → `runAsNonRoot` refuses to start it.
After setting a user, the next error appears in the logs:

```bash
kubectl -n secctx-5 logs deploy/reporter          # sh: can't create /tmp/report.txt: Read-only file system
```

Fix both (`kubectl -n secctx-5 edit deploy reporter`):

```yaml
    spec:
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000              # (container level works too)
      volumes:
      - name: tmp
        emptyDir: {}
      containers:
      - name: reporter
        image: busybox:1.36
        command: ["sh", "-c", "date > /tmp/report.txt && echo report written && sleep 3600"]
        securityContext:
          readOnlyRootFilesystem: true
          allowPrivilegeEscalation: false
        volumeMounts:
        - name: tmp
          mountPath: /tmp
```

```bash
kubectl -n secctx-5 rollout status deploy reporter
kubectl -n secctx-5 exec deploy/reporter -- cat /tmp/report.txt
```
