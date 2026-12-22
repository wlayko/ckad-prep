#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns nodeport-3
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: echo, namespace: nodeport-3}
spec:
  replicas: 1
  selector:
    matchLabels: {app: echo, component: api}
  template:
    metadata:
      labels: {app: echo, component: api}
    spec:
      containers:
      - name: echo
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /a /b && echo 'echo api' > /a/index.html && echo 'echo admin' > /b/index.html && httpd -p 5679 -h /b && httpd -f -p 5678 -h /a"]
EOF
wait_deploy nodeport-3 echo
setup_done
