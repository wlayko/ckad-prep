#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rbac-2
kubectl -n rbac-2 create configmap release-config --from-literal=version=1.4.2 >/dev/null
kubectl -n rbac-2 create configmap other-config --from-literal=foo=bar >/dev/null
setup_done
