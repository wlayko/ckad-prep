# Solution — storage-2

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: ckad-local
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: uploads-pvc
  namespace: storage-2
spec:
  storageClassName: ckad-local
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 2Gi
```

```bash
kubectl apply -f sc-pvc.yaml
kubectl -n storage-2 get pvc       # Pending – "waiting for first consumer to be created before binding"
```

```bash
kubectl -n storage-2 create deployment uploader --image=busybox:1.36 --dry-run=client -o yaml -- sleep 3600 > d.yaml
```

```yaml
    spec:
      volumes:
      - name: uploads
        persistentVolumeClaim:
          claimName: uploads-pvc
      containers:
      - name: busybox
        image: busybox:1.36
        command: ["sleep", "3600"]
        volumeMounts:
        - name: uploads
          mountPath: /uploads
```

```bash
kubectl apply -f d.yaml
kubectl -n storage-2 get pvc uploads-pvc      # Bound
kubectl get pv                                # pvc-<uid>  2Gi  RWO  Delete  Bound  storage-2/uploads-pvc  ckad-local
```

Static vs dynamic: **static** = you create the PV and the PVC binds to it. **Dynamic** = the PVC names a
StorageClass and its provisioner creates the PV. `WaitForFirstConsumer` delays that until a Pod uses the
claim (so the volume is created on the right node). `Immediate` provisions right away.
