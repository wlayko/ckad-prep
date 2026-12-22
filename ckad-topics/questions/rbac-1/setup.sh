#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rbac-1
make_qdata
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: monitor
  namespace: rbac-1
spec:
  replicas: 1
  selector:
    matchLabels: {app: monitor}
  template:
    metadata:
      labels: {app: monitor}
    spec:
      containers:
      - name: monitor
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo monitoring; sleep 30; done"]
EOF
setup_done
