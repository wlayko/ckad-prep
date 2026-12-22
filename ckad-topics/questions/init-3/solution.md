# Solution — init-3

```bash
kubectl -n init-3 logs deploy/config-app          # missing /config/app.conf
kubectl -n init-3 edit deploy config-app
```

```yaml
    spec:
      volumes:
      - name: config
        emptyDir: {}
      initContainers:                       # sibling of "containers", same indentation
      - name: init-base
        image: busybox:1.36
        command: ["sh", "-c", "echo env=prod > /config/app.conf"]
        volumeMounts:
        - name: config
          mountPath: /config
      - name: init-extra
        image: busybox:1.36
        command: ["sh", "-c", "echo feature=on >> /config/app.conf"]   # >> appends
        volumeMounts:
        - name: config
          mountPath: /config
      containers:
      - name: app
        ...
```

```bash
kubectl -n init-3 rollout status deploy config-app
kubectl -n init-3 logs deploy/config-app -c app   # env=prod  feature=on
```

- Init containers run **one after another** in list order; each must exit 0 before the next starts.
- If one fails, the kubelet restarts it (with the Pod's restartPolicy); the app containers never start.
- Init containers do not support readiness/liveness probes (except native sidecars, see init-4).
