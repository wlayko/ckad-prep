# Solution — init-4

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: app-with-sidecar
  namespace: init-4
spec:
  volumes:
  - name: logs
    emptyDir: {}
  initContainers:
  - name: log-shipper
    image: busybox:1.36
    restartPolicy: Always            # ← makes it a native sidecar: starts first, keeps running
    command: ["sh", "-c", "touch /logs/app.log; tail -F /logs/app.log"]
    volumeMounts:
    - name: logs
      mountPath: /logs
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh", "-c", "while true; do echo \"$(date) order processed\" >> /logs/app.log; sleep 2; done"]
    volumeMounts:
    - name: logs
      mountPath: /logs
```

```bash
kubectl apply -f sidecar.yaml
kubectl -n init-4 get pod app-with-sidecar        # READY 2/2
kubectl -n init-4 logs app-with-sidecar -c log-shipper -f
```

Classic init container vs native sidecar:
- classic: must **exit** before the next one starts; the Pod stays `Init:0/1` until then.
- `restartPolicy: Always`: the kubelet starts it, waits until it is **started** (or its startupProbe passes), then
  continues. It keeps running alongside the app, is restarted if it dies, and is stopped **after** the app containers.
- A sidecar in `containers:` (the old way) has no start-order guarantee and keeps Jobs from completing.
