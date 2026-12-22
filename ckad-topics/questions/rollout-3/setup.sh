#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rollout-3
kubectl -n rollout-3 create deployment api --image=nginx:1.24-alpine --replicas=4 >/dev/null
kubectl -n rollout-3 create deployment legacy-batch --image=nginx:1.24-alpine --replicas=2 >/dev/null
wait_deploy rollout-3 api; wait_deploy rollout-3 legacy-batch
setup_done
