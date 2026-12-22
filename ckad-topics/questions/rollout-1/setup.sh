#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rollout-1
make_qdata
kubectl -n rollout-1 create deployment webapp --image=nginx:1.24-alpine --replicas=3 >/dev/null   # container name: nginx
kubectl -n rollout-1 annotate deployment webapp kubernetes.io/change-cause="initial release nginx 1.24" --overwrite >/dev/null
wait_deploy rollout-1 webapp
setup_done
