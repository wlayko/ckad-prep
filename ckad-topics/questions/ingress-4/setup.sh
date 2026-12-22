#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns ingress-4
make_qdata
openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=*.ckad.local" \
  -keyout "$QDATA/tls.key" -out "$QDATA/tls.crt" >/dev/null 2>&1
for app in main docs fallback; do
  kubectl -n ingress-4 create deployment "$app" --image=nginx:1.25-alpine --port=80 >/dev/null
  kubectl -n ingress-4 expose deployment "$app" --name="$app-svc" --port=80 >/dev/null
done
setup_done
