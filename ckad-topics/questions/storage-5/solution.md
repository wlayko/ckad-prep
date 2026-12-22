# Solution — storage-5

```bash
kubectl get sc                         # "(default)" marks default classes
```

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: ckad-fast
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
```

```bash
kubectl apply -f ckad-fast.yaml
# remove the default flag from every other class
kubectl annotate sc legacy-sc storageclass.kubernetes.io/is-default-class=false --overwrite
#   (repeat for any other class shown as "(default)")
kubectl get sc                         # only ckad-fast (default)
```

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: auto-pvc
  namespace: storage-5
spec:                                   # no storageClassName → the default class is filled in
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 1Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: auto-consumer
  namespace: storage-5
spec:
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: auto-pvc
  containers:
  - name: auto-consumer
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: data
      mountPath: /data
```

Notes
- The default class is filled in **when the PVC is created** – change the default first, then create the PVC.
- `storageClassName: ""` (empty string) means "no class" → only binds to PVs without a class (static).
- The annotation value must be the string `"true"`.
