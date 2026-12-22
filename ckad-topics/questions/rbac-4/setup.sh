#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rbac-4 rbac-4-apps
kubectl -n rbac-4 create serviceaccount auditor >/dev/null
kubectl -n rbac-4-apps create deployment sample --image=nginx:1.25-alpine >/dev/null
setup_done
