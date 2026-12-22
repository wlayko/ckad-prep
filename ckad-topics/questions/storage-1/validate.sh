#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=storage-1
section "PersistentVolume"
expect_mem "logs-pv capacity 1Gi"          "$(jpc pv/logs-pv '{.spec.capacity.storage}')" 1Gi
expect "logs-pv accessModes RWO"           "$(jpc pv/logs-pv '{.spec.accessModes[*]}')" "ReadWriteOnce"
expect "logs-pv reclaimPolicy Retain"      "$(jpc pv/logs-pv '{.spec.persistentVolumeReclaimPolicy}')" "Retain"
expect "logs-pv storageClassName manual"   "$(jpc pv/logs-pv '{.spec.storageClassName}')" "manual"
expect "logs-pv hostPath /mnt/ckad/logs"   "$(jpc pv/logs-pv '{.spec.hostPath.path}')" "/mnt/ckad/logs"
section "PersistentVolumeClaim"
expect_mem "logs-pvc requests 500Mi"       "$(jp $NS pvc/logs-pvc '{.spec.resources.requests.storage}')" 500Mi
expect "logs-pvc is Bound"                 "$(jp $NS pvc/logs-pvc '{.status.phase}')" "Bound"
expect "logs-pvc bound to logs-pv"         "$(jp $NS pvc/logs-pvc '{.spec.volumeName}')" "logs-pv"
section "Pod"
expect "volume 'logs' uses claim logs-pvc" "$(jp $NS pod/log-writer '{.spec.volumes[?(@.name=="logs")].persistentVolumeClaim.claimName}')" "logs-pvc"
expect "volume 'logs' mounted at /var/log/app" "$(jp $NS pod/log-writer '{.spec.containers[0].volumeMounts[?(@.name=="logs")].mountPath}')" "/var/log/app"
check  "log-writer is Ready"               pod_ready $NS log-writer
sleep 6
check  "app.log is being written"          kexec $NS log-writer test -s /var/log/app/app.log
summary
