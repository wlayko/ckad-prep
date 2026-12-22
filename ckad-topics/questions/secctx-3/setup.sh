#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns secctx-3
make_qdata
cat > "$QDATA/billing.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
  namespace: secctx-3
spec:
  replicas: 2
  selector:
    matchLabels:
      app: billing
  template:
    metadata:
      labels:
        app: billing
    spec:
      containers:
      - name: billing
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo billing run by uid $(id -u); sleep 10; done"]
        resources: {}
        securityContext: {}
      dnsPolicy: ClusterFirst
      restartPolicy: Always
      securityContext: {}
      terminationGracePeriodSeconds: 30
EOF
kubectl apply -f "$QDATA/billing.yaml" >/dev/null
wait_deploy secctx-3 billing
setup_done
