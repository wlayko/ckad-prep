#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns secret-6
make_qdata
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=shop.ckad.local" \
  -keyout "$QDATA/tls.key" -out "$QDATA/tls.crt" >/dev/null 2>&1
kubectl -n secret-6 create serviceaccount deployer >/dev/null
setup_done
