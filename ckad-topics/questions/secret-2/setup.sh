#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns secret-2
make_qdata
cat > "$QDATA/app.env" <<'EOF'
API_KEY=ak-7f3e9c21
API_ENDPOINT=https://api.payments.internal
LOG_LEVEL=info
EOF
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payment-api
  namespace: secret-2
spec:
  replicas: 2
  selector:
    matchLabels: {app: payment-api}
  template:
    metadata:
      labels: {app: payment-api}
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
EOF
wait_deploy secret-2 payment-api
setup_done
