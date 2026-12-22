#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_local_path
make_qdata
A='storageclass\.kubernetes\.io/is-default-class'
if [ ! -f "$QDATA/.orig-default" ]; then
  kubectl get sc -o jsonpath="{range .items[?(@.metadata.annotations.$A==\"true\")]}{.metadata.name}{\" \"}{end}" > "$QDATA/.orig-default"
fi
kubectl delete sc ckad-fast --ignore-not-found >/dev/null 2>&1
kapply <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: legacy-sc
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
EOF
ensure_ns storage-5
info "Original default StorageClass(es): $(cat "$QDATA/.orig-default")"
setup_done
