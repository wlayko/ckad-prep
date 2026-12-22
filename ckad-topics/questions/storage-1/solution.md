# Solution — storage-1

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: logs-pv                   # cluster-scoped: no namespace
spec:
  capacity:
    storage: 1Gi
  accessModes: ["ReadWriteOnce"]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath:
    path: /mnt/ckad/logs
    type: DirectoryOrCreate
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: logs-pvc
  namespace: storage-1
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: manual        # must match the PV (otherwise the default class is used)
  resources:
    requests:
      storage: 500Mi              # ≤ PV capacity
---
apiVersion: v1
kind: Pod
metadata:
  name: log-writer
  namespace: storage-1
spec:
  volumes:                        # 1) Pod level: volume → PVC
  - name: logs
    persistentVolumeClaim:
      claimName: logs-pvc
  containers:
  - name: log-writer
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date >> /var/log/app/app.log; sleep 5; done"]
    volumeMounts:                 # 2) container level: mount the named volume
    - name: logs
      mountPath: /var/log/app
```

```bash
kubectl get pv logs-pv                      # STATUS Bound, CLAIM storage-1/logs-pvc
kubectl -n storage-1 get pvc logs-pvc       # Bound  VOLUME logs-pv  CAPACITY 1Gi
kubectl -n storage-1 exec log-writer -- tail -3 /var/log/app/app.log
```

Binding rules: same `storageClassName`, the PV supports the requested access mode, PV capacity ≥ request
(the PVC then shows the PV's full capacity). Use `spec.volumeName: logs-pv` in the PVC to force a specific PV.
