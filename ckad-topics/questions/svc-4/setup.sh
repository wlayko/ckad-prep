#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns svc-4
make_qdata
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: cache, namespace: svc-4}
spec:
  replicas: 3
  selector:
    matchLabels: {app: cache}
  template:
    metadata:
      labels: {app: cache}
    spec:
      containers:
      - name: cache
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www /m && echo \"cache $HOSTNAME\" > /www/index.html && echo 'cache_hits 99' > /m/index.html && httpd -p 9090 -h /m && httpd -f -p 8080 -h /www"]
        ports:
        - name: http
          containerPort: 8080
        - name: metrics
          containerPort: 9090
EOF
wait_deploy svc-4 cache
setup_done
