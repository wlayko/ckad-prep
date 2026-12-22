#!/usr/bin/env bash
# Installs the rancher local-path dynamic provisioner (provisioner name: rancher.io/local-path).
# It is used by the dynamic-provisioning storage questions. It does NOT become the default class.
set -euo pipefail
VERSION="${LOCAL_PATH_VERSION:-v0.0.30}"
URL="https://raw.githubusercontent.com/rancher/local-path-provisioner/${VERSION}/deploy/local-path-storage.yaml"
echo "Installing local-path-provisioner ${VERSION} …"
kubectl apply -f "$URL" >/dev/null
kubectl -n local-path-storage rollout status deploy/local-path-provisioner --timeout=180s
echo "Done. StorageClass 'local-path' (provisioner rancher.io/local-path) is available."
