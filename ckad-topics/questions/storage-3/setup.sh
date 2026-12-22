#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
kubectl delete pv reports-pv --ignore-not-found >/dev/null 2>&1
ensure_ns storage-3
kapply <<'EOF'
apiVersion: v1
kind: PersistentVolume
metadata: {name: reports-pv}
spec:
  capacity: {storage: 1Gi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: slow
  hostPath: {path: /mnt/ckad/reports, type: DirectoryOrCreate}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: reports-pvc, namespace: storage-3}
spec:
  storageClassName: slow
  accessModes: [ReadWriteMany]
  resources:
    requests: {storage: 2Gi}
---
apiVersion: v1
kind: Pod
metadata: {name: reports, namespace: storage-3}
spec:
  volumes:
  - name: data
    persistentVolumeClaim: {claimName: reports-pvc}
  containers:
  - name: reports
    image: busybox:1.36
    command: ["sh", "-c", "echo report > /reports/latest.txt && sleep 3600"]
    volumeMounts:
    - name: data
      mountPath: /reports
EOF
setup_done
