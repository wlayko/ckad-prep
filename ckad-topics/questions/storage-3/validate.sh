#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=storage-3
section "PV unchanged"
expect "reports-pv: 1Gi / RWO / slow / Retain" "$(jpc pv/reports-pv '{.spec.capacity.storage}/{.spec.accessModes[*]}/{.spec.storageClassName}/{.spec.persistentVolumeReclaimPolicy}')" "1Gi/ReadWriteOnce/slow/Retain"
section "PVC"
expect "reports-pvc is Bound"                "$(jp $NS pvc/reports-pvc '{.status.phase}')" "Bound"
expect "reports-pvc bound to reports-pv"     "$(jp $NS pvc/reports-pvc '{.spec.volumeName}')" "reports-pv"
expect "reports-pvc accessModes RWO"         "$(jp $NS pvc/reports-pvc '{.spec.accessModes[*]}')" "ReadWriteOnce"
section "Pod"
check  "Pod reports is Ready"                pod_ready $NS reports
expect "/reports is backed by reports-pvc"   "$(jp $NS pod/reports '{.spec.volumes[*].persistentVolumeClaim.claimName}')" "reports-pvc"
check  "/reports/latest.txt was written"     kexec $NS reports test -s /reports/latest.txt
summary
