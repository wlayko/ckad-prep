# storage-1 — Static provisioning: PV → PVC → Pod volume → volumeMount

**Namespace:** `storage-1`

## Task

1. Create a PersistentVolume `logs-pv`:
   capacity `1Gi`, access mode `ReadWriteOnce`, reclaim policy `Retain`, storageClassName `manual`,
   `hostPath` `/mnt/ckad/logs` (type `DirectoryOrCreate`).
2. Create a PersistentVolumeClaim `logs-pvc` in namespace `storage-1`: request `500Mi`, `ReadWriteOnce`,
   storageClassName `manual`. It must bind to `logs-pv`.
3. Create a Pod `log-writer` (image `busybox:1.36`) that runs
   `sh -c 'while true; do date >> /var/log/app/app.log; sleep 5; done'` and mounts the claim at `/var/log/app`
   through a volume named `logs`.
