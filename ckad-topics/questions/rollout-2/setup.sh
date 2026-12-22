#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rollout-2
make_qdata
N=rollout-2
kubectl -n $N create deployment checkout --image=nginx:1.23-alpine --replicas=3 >/dev/null
kubectl -n $N patch deployment checkout -p '{"spec":{"progressDeadlineSeconds":60}}' >/dev/null
kubectl -n $N annotate deployment checkout kubernetes.io/change-cause="release 1.0" --overwrite >/dev/null
wait_deploy $N checkout
i=2
for img in nginx:1.24-alpine nginx:1.25-alpine; do
  kubectl -n $N set image deployment/checkout nginx=$img >/dev/null
  kubectl -n $N annotate deployment checkout kubernetes.io/change-cause="release $i.0" --overwrite >/dev/null
  wait_deploy $N checkout
  i=$((i+1))
done
kubectl -n $N set image deployment/checkout nginx=nginx:1.25-alpine-hotfix >/dev/null
kubectl -n $N annotate deployment checkout kubernetes.io/change-cause="release 4.0 hotfix" --overwrite >/dev/null
setup_done
