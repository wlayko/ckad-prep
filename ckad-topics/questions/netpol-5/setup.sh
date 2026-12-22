#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns netpol-5
web_pod   netpol-5 fetcher app=fetcher 8080 "fetcher ok"
sleep_pod netpol-5 worker  app=worker
sleep_pod netpol-5 intruder app=intruder
kubectl -n netpol-5 expose pod fetcher --name=fetcher-svc --port=8080 >/dev/null
for p in fetcher worker intruder; do wait_pod netpol-5 $p; done
setup_done
