#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns svc-2
make_qdata
kapply <<'EOF'
apiVersion: v1
kind: Service
metadata: {name: payments-svc, namespace: svc-2}
spec:
  selector: {app: payments, env: prod}
  ports:
  - port: 8080
    targetPort: 8080
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: payments, namespace: svc-2}
spec:
  replicas: 2
  selector:
    matchLabels: {app: payments}
  template:
    metadata:
      labels: {app: payments, env: production}
    spec:
      containers:
      - name: payments
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo \"payments v2 from $HOSTNAME\" > /www/index.html && httpd -f -p 8080 -h /www"]
---
apiVersion: v1
kind: Pod
metadata:
  name: legacy-payments
  namespace: svc-2
  labels: {app: payments, env: prod, version: legacy}
spec:
  containers:
  - name: payments
    image: busybox:1.36
    command: ["sh", "-c", "mkdir -p /www && echo 'LEGACY payments v1' > /www/index.html && httpd -f -p 8080 -h /www"]
EOF
kubectl -n svc-2 get svc payments-svc -o jsonpath='{.metadata.resourceVersion}' > "$QDATA/.svc-rv"
wait_deploy svc-2 payments
setup_done
