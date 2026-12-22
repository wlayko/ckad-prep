# storage-5 — Default StorageClass and a PVC without storageClassName

**Namespace:** `storage-5`

The cluster has a StorageClass `legacy-sc` that is currently marked as default. The provisioner
`rancher.io/local-path` is installed. (Cleanup restores the cluster's original default class.)

## Task

1. Create a StorageClass `ckad-fast` (provisioner `rancher.io/local-path`, reclaimPolicy `Delete`,
   volumeBindingMode `WaitForFirstConsumer`).
2. Make `ckad-fast` the **only** default StorageClass in the cluster.
3. Create a PVC `auto-pvc` (`1Gi`, `ReadWriteOnce`) in namespace `storage-5` **without** setting
   `storageClassName`, and a Pod `auto-consumer` (image `busybox:1.36`, command `sleep 3600`) that mounts it at `/data`.
4. `auto-pvc` must end up using `ckad-fast` and be `Bound`.
