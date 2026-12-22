#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns svc-1
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: orders, namespace: svc-1}
spec:
  replicas: 3
  selector:
    matchLabels: {app: orders, tier: backend}
  template:
    metadata:
      labels: {app: orders, tier: backend}
    spec:
      containers:
      - name: orders
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata: {name: orders-svc, namespace: svc-1}
spec:
  selector: {app: order, tier: backend}
  ports:
  - port: 80
    targetPort: 80
EOF
wait_deploy svc-1 orders
setup_done
