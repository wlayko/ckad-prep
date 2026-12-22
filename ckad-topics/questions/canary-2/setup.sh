#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns canary-2
make_qdata
version_yaml canary-2 api-v1 10 v1 "app: api, version: v1" | kapply
kapply <<'EOF'
apiVersion: v1
kind: Service
metadata: {name: api-svc, namespace: canary-2}
spec:
  selector: {app: api}
  ports:
  - port: 80
    targetPort: 8080
EOF
kubectl -n canary-2 get svc api-svc -o jsonpath='{.metadata.resourceVersion}' > "$QDATA/.svc-rv"
wait_deploy canary-2 api-v1
setup_done
