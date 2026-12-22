#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns ingress-1
kubectl -n ingress-1 create deployment web --image=nginx:1.25-alpine --replicas=2 --port=80 >/dev/null
kubectl -n ingress-1 expose deployment web --name=web-svc --port=80 --target-port=80 >/dev/null
wait_deploy ingress-1 web
setup_done
