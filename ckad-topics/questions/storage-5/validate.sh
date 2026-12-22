#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=storage-5
A='storageclass\.kubernetes\.io/is-default-class'
section "StorageClasses"
expect "ckad-fast provisioner"                 "$(jpc sc/ckad-fast '{.provisioner}')" "rancher.io/local-path"
expect "ckad-fast reclaimPolicy Delete"        "$(jpc sc/ckad-fast '{.reclaimPolicy}')" "Delete"
expect "ckad-fast WaitForFirstConsumer"        "$(jpc sc/ckad-fast '{.volumeBindingMode}')" "WaitForFirstConsumer"
expect "ckad-fast is default"                  "$(jpc sc/ckad-fast "{.metadata.annotations.$A}")" "true"
expect "ckad-fast is the ONLY default class"   "$(kubectl get sc -o jsonpath="{range .items[?(@.metadata.annotations.$A==\"true\")]}{.metadata.name}{\" \"}{end}" 2>/dev/null | xargs)" "ckad-fast"
section "PVC + Pod"
expect "auto-pvc storageClassName ckad-fast"   "$(jp $NS pvc/auto-pvc '{.spec.storageClassName}')" "ckad-fast"
expect "auto-pvc Bound"                        "$(jp $NS pvc/auto-pvc '{.status.phase}')" "Bound"
expect "auto-consumer mounts auto-pvc at /data" "$(jp $NS pod/auto-consumer '{.spec.volumes[*].persistentVolumeClaim.claimName}:{.spec.containers[0].volumeMounts[*].mountPath}')" "auto-pvc:/data"
check  "auto-consumer Ready"                   pod_ready $NS auto-consumer
summary
