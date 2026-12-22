#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=storage-2
section "StorageClass"
expect "provisioner rancher.io/local-path"     "$(jpc sc/ckad-local '{.provisioner}')" "rancher.io/local-path"
expect "reclaimPolicy Delete"                  "$(jpc sc/ckad-local '{.reclaimPolicy}')" "Delete"
expect "volumeBindingMode WaitForFirstConsumer" "$(jpc sc/ckad-local '{.volumeBindingMode}')" "WaitForFirstConsumer"
expect_match "not the default class"           "$(jpc sc/ckad-local '{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}')" '^(false)?$'
section "PVC + PV"
expect "uploads-pvc storageClassName ckad-local" "$(jp $NS pvc/uploads-pvc '{.spec.storageClassName}')" "ckad-local"
expect_mem "uploads-pvc requests 2Gi"          "$(jp $NS pvc/uploads-pvc '{.spec.resources.requests.storage}')" 2Gi
expect "uploads-pvc accessModes RWO"           "$(jp $NS pvc/uploads-pvc '{.spec.accessModes[*]}')" "ReadWriteOnce"
expect "uploads-pvc is Bound"                  "$(jp $NS pvc/uploads-pvc '{.status.phase}')" "Bound"
PV=$(jp $NS pvc/uploads-pvc '{.spec.volumeName}')
expect "PV was provisioned dynamically"        "$([ -n "$PV" ] && jpc "pv/$PV" '{.metadata.annotations.pv\.kubernetes\.io/provisioned-by}')" "rancher.io/local-path"
section "Deployment"
expect "uploader mounts uploads-pvc"           "$(jp $NS deploy/uploader '{.spec.template.spec.volumes[*].persistentVolumeClaim.claimName}')" "uploads-pvc"
expect "mounted at /uploads"                   "$(jp $NS deploy/uploader '{.spec.template.spec.containers[0].volumeMounts[*].mountPath}')" "/uploads"
check  "uploader available"                    deploy_ready $NS uploader
check  "Pod can write to /uploads"             kexec $NS "$(deploy_pod $NS uploader)" touch /uploads/test-file
summary
