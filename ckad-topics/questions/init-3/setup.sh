#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns init-3
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: config-app, namespace: init-3}
spec:
  replicas: 2
  selector:
    matchLabels: {app: config-app}
  template:
    metadata:
      labels: {app: config-app}
    spec:
      volumes:
      - name: config
        emptyDir: {}
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "test -f /config/app.conf || { echo 'missing /config/app.conf'; exit 1; }; cat /config/app.conf; sleep 3600"]
        volumeMounts:
        - name: config
          mountPath: /config
EOF
setup_done
