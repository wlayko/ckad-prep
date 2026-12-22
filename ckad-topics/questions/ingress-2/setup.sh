#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns ingress-2
for app in api shop; do
kapply <<EOF
apiVersion: apps/v1
kind: Deployment
metadata: {name: $app, namespace: ingress-2}
spec:
  replicas: 1
  selector:
    matchLabels: {app: $app}
  template:
    metadata:
      labels: {app: $app}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo '$app service' > /www/index.html && httpd -f -p 8080 -h /www"]
        ports:
        - containerPort: 8080
EOF
done
kapply <<'EOF'
apiVersion: v1
kind: Service
metadata: {name: api-svc, namespace: ingress-2}
spec:
  selector: {app: api}
  ports:
  - name: http-api
    port: 8080
    targetPort: 8080
---
apiVersion: v1
kind: Service
metadata: {name: shop-svc, namespace: ingress-2}
spec:
  selector: {app: shop}
  ports:
  - name: web
    port: 80
    targetPort: 8080
EOF
wait_deploy ingress-2 api; wait_deploy ingress-2 shop
setup_done
