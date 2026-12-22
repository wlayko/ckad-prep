# storage-2 — Dynamic provisioning: StorageClass → PVC → (automatic PV) → Deployment

**Namespace:** `storage-2`

A dynamic provisioner with the name `rancher.io/local-path` is installed in the cluster.

## Task

1. Create a StorageClass `ckad-local`: provisioner `rancher.io/local-path`, reclaimPolicy `Delete`,
   volumeBindingMode `WaitForFirstConsumer`. It must **not** be the default class.
2. Create a PVC `uploads-pvc` in namespace `storage-2`: `2Gi`, `ReadWriteOnce`, StorageClass `ckad-local`.
3. Create a Deployment `uploader` (1 replica, image `busybox:1.36`, command `sleep 3600`) that mounts the
   claim at `/uploads`.
4. Confirm that a PersistentVolume was provisioned automatically.
