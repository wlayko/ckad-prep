#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns canary-1
make_qdata
version_yaml canary-1 web-stable 4 v1 "app: web, track: stable" > "$QDATA/web-stable.yaml"
kubectl apply -f "$QDATA/web-stable.yaml" >/dev/null
kapply <<'EOF'
apiVersion: v1
kind: Service
metadata: {name: web-svc, namespace: canary-1}
spec:
  selector: {app: web, track: stable}
  ports:
  - port: 80
    targetPort: 8080
EOF
wait_deploy canary-1 web-stable
setup_done
