#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rollout-4
kubectl -n rollout-4 create deployment frontend --image=nginx:1.24-alpine --replicas=3 >/dev/null
wait_deploy rollout-4 frontend
setup_done
