# Solution — storage-3

```bash
kubectl -n storage-3 describe pod reports          # pod has unbound immediate PersistentVolumeClaims
kubectl -n storage-3 describe pvc reports-pvc      # no persistent volumes available for this claim …
kubectl get pv reports-pv -o yaml | grep -A3 -E 'capacity|accessModes|storageClassName'
kubectl -n storage-3 get pvc reports-pvc -o yaml | grep -A3 -E 'accessModes|requests|storageClassName'
```

| | PV | PVC | Problem |
|---|---|---|---|
| storageClassName | slow | slow | ok |
| accessModes | RWO | **RWX** | PV must support the requested mode |
| size | 1Gi | **2Gi** | request must be ≤ capacity |

Most PVC spec fields are immutable → export, fix, delete and recreate. The PVC is protected while a
Pod uses it, so delete the Pod first:

```bash
kubectl -n storage-3 get pod reports -o yaml > pod.yaml
kubectl -n storage-3 get pvc reports-pvc -o yaml > pvc.yaml
vi pvc.yaml     # accessModes: [ReadWriteOnce], storage: 1Gi (or less); remove status/uid/resourceVersion/annotations
kubectl -n storage-3 delete pod reports --now
kubectl -n storage-3 delete pvc reports-pvc
kubectl apply -f pvc.yaml
kubectl apply -f pod.yaml       # (remove status/uid etc. or recreate from scratch)
kubectl -n storage-3 get pvc,pod
```

Shortcut: `kubectl replace --force -f pvc.yaml` deletes and recreates in one step.
