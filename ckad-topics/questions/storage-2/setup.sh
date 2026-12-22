#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_local_path
kubectl delete sc ckad-local --ignore-not-found >/dev/null 2>&1
ensure_ns storage-2
setup_done
