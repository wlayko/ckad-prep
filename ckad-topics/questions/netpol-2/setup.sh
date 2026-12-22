#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns netpol-2
sleep_pod netpol-2 frontend app=frontend
web_pod   netpol-2 backend app=backend 8080 "backend ok"
web_pod   netpol-2 cache   app=cache   6379 "cache ok"
kubectl -n netpol-2 expose pod backend --name=backend-svc --port=8080 >/dev/null
kubectl -n netpol-2 expose pod cache   --name=cache-svc   --port=6379 >/dev/null
for p in frontend backend cache; do wait_pod netpol-2 $p; done
setup_done
