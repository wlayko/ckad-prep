#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns secret-4
make_qdata
kubectl -n secret-4 create secret generic mysql-auth \
  --from-literal=Username=dbadmin --from-literal=Password=Ch4ngeMe-42 >/dev/null
kubectl -n secret-4 get secret mysql-auth -o jsonpath='{.metadata.uid} {.metadata.resourceVersion}' > "$QDATA/.secret-id"
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: inventory
  namespace: secret-4
spec:
  replicas: 2
  selector:
    matchLabels: {app: inventory}
  template:
    metadata:
      labels: {app: inventory}
    spec:
      containers:
      - name: inventory
        image: nginx:1.25-alpine
        env:
        - name: DB_USERNAME
          valueFrom:
            secretKeyRef:
              name: mysql-credentials
              key: username
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: mysql-credentials
              key: password
EOF
setup_done
