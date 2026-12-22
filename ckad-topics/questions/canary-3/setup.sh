#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns canary-3
make_qdata
version_yaml canary-3 shop-stable 3 v1        "app: shop, track: stable" | kapply
version_yaml canary-3 shop-canary 1 v2-broken "app: shop, track: canary" | kapply
kapply <<'EOF'
apiVersion: v1
kind: Service
metadata: {name: shop-svc, namespace: canary-3}
spec:
  selector: {app: shop}
  ports:
  - port: 80
    targetPort: 8080
EOF
kubectl -n canary-3 get deploy shop-canary -o jsonpath='{.metadata.generation}' > "$QDATA/.gen"
wait_deploy canary-3 shop-stable; wait_deploy canary-3 shop-canary
setup_done
