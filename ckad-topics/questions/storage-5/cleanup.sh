#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
delete_ns storage-5
delete_pvs_of_ns storage-5
kubectl delete sc ckad-fast legacy-sc --ignore-not-found >/dev/null 2>&1
for sc in $(cat "$QDATA/.orig-default" 2>/dev/null); do
  kubectl annotate sc "$sc" storageclass.kubernetes.io/is-default-class=true --overwrite >/dev/null 2>&1 \
    && info "restored default StorageClass: $sc"
done
remove_qdata
cleanup_done
