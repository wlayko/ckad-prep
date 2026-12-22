#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns canary-4
version_yaml canary-4 checkout-stable 3 v1 "app: checkout, track: stable" | kapply
version_yaml canary-4 checkout-canary 1 v2 "app: checkout, track: canary" | kapply
kapply <<'EOF'
apiVersion: v1
kind: Service
metadata: {name: checkout-svc, namespace: canary-4}
spec:
  selector: {app: checkout}
  ports:
  - port: 80
    targetPort: 8080
EOF
wait_deploy canary-4 checkout-stable; wait_deploy canary-4 checkout-canary
setup_done
