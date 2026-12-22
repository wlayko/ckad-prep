#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns nodeport-2
make_qdata
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: reports, namespace: nodeport-2}
spec:
  replicas: 2
  selector:
    matchLabels: {app: reports}
  template:
    metadata:
      labels: {app: reports}
    spec:
      containers:
      - name: reports
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo 'monthly report ready' > /www/index.html && httpd -f -p 8080 -h /www"]
---
apiVersion: v1
kind: Service
metadata: {name: reports-svc, namespace: nodeport-2}
spec:
  selector: {app: reports}
  ports:
  - port: 80
    targetPort: 8080
EOF
wait_deploy nodeport-2 reports
setup_done
