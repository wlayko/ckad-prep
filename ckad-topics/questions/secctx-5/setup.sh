#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns secctx-5
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: reporter, namespace: secctx-5}
spec:
  replicas: 2
  selector:
    matchLabels: {app: reporter}
  template:
    metadata:
      labels: {app: reporter}
    spec:
      securityContext:
        runAsNonRoot: true
      containers:
      - name: reporter
        image: busybox:1.36
        command: ["sh", "-c", "date > /tmp/report.txt && echo report written && sleep 3600"]
        securityContext:
          readOnlyRootFilesystem: true
          allowPrivilegeEscalation: false
EOF
setup_done
