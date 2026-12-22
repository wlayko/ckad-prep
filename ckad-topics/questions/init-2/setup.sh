#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns init-2
make_qdata
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: orders-db, namespace: init-2}
spec:
  replicas: 1
  selector:
    matchLabels: {app: orders-db, tier: database}
  template:
    metadata:
      labels: {app: orders-db, tier: database}
    spec:
      containers:
      - name: db
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo 'db ready' > /www/index.html && httpd -f -p 5432 -h /www"]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: orders-app, namespace: init-2}
spec:
  replicas: 2
  selector:
    matchLabels: {app: orders-app}
  template:
    metadata:
      labels: {app: orders-app}
    spec:
      initContainers:
      - name: wait-for-db
        image: busybox:1.36
        command:
        - sh
        - -c
        - |
          until nslookup orders-db-svc.init-2.svc.cluster.local >/dev/null 2>&1; do
            echo "waiting for service orders-db-svc ..."; sleep 3
          done
          until wget -qO- -T 2 http://orders-db-svc:5432 >/dev/null 2>&1; do
            echo "orders-db-svc resolves, waiting for port 5432 ..."; sleep 3
          done
          echo "database reachable"
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "echo orders app started; sleep 3600"]
EOF
kubectl -n init-2 get deploy orders-app -o jsonpath='{.metadata.generation}' > "$QDATA/.gen"
wait_deploy init-2 orders-db
setup_done
