# storage-3 — Troubleshoot: Pod Pending because its PVC does not bind

**Namespace:** `storage-3`

Pod `reports` stays `Pending`. It should use the existing PersistentVolume `reports-pv` through claim `reports-pvc`.

## Task

1. Find out why `reports-pvc` does not bind to `reports-pv`.
2. Make Pod `reports` run with `reports-pv` mounted at `/reports`.
   - Do **not** modify the PersistentVolume.
   - The claim must still be named `reports-pvc` and the Pod `reports`.
