#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns netpol-1
web_pod   netpol-1 db  app=db 5432 "db ok"
sleep_pod netpol-1 api app=api
sleep_pod netpol-1 web app=web
kubectl -n netpol-1 expose pod db --name=db-svc --port=5432 >/dev/null
for p in db api web; do wait_pod netpol-1 $p; done
setup_done
