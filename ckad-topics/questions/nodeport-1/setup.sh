#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns nodeport-1
kubectl -n nodeport-1 create deployment frontend --image=nginx:1.25-alpine --replicas=2 --port=80 >/dev/null
wait_deploy nodeport-1 frontend
setup_done
