#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns svc-3
make_qdata
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: inventory, namespace: svc-3}
spec:
  replicas: 2
  selector:
    matchLabels: {app: inventory}
  template:
    metadata:
      labels: {app: inventory}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www /metrics && echo 'inventory app' > /www/index.html && echo 'items_total 1337' > /metrics/index.html && httpd -p 9100 -h /metrics && httpd -f -p 8080 -h /www"]
        ports:
        - name: http
          containerPort: 8080
        - name: metrics
          containerPort: 9100
---
apiVersion: v1
kind: Service
metadata: {name: inventory-svc, namespace: svc-3}
spec:
  selector: {app: inventory}
  ports:
  - name: http
    port: 80
    targetPort: 9090
---
apiVersion: v1
kind: Service
metadata: {name: inventory-metrics, namespace: svc-3}
spec:
  selector: {app: inventory}
  ports:
  - name: metrics
    port: 9100
    targetPort: metric
EOF
kubectl -n svc-3 get deploy inventory -o jsonpath='{.metadata.generation}' > "$QDATA/.gen"
wait_deploy svc-3 inventory
setup_done
