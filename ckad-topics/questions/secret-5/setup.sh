#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns secret-5
make_qdata
kubectl -n secret-5 create secret generic legacy-app-secret \
  --from-literal=api-token=tok-91be22f0c4d7 \
  --from-literal=db-url=postgres://app:pw@db:5432/app >/dev/null
setup_done
