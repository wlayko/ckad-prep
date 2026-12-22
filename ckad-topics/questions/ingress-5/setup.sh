#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns ingress-5
make_qdata
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: catalog, namespace: ingress-5}
spec:
  replicas: 2
  selector:
    matchLabels: {app: catalog}
  template:
    metadata:
      labels: {app: catalog}
    spec:
      containers:
      - name: catalog
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo 'catalog: 42 products' > /www/index.html && httpd -f -p 8080 -h /www"]
EOF
wait_deploy ingress-5 catalog
setup_done
