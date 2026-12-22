#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns res-4
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: memory-hog, namespace: res-4}
spec:
  replicas: 1
  selector:
    matchLabels: {app: memory-hog}
  template:
    metadata:
      labels: {app: memory-hog}
    spec:
      containers:
      - name: stress
        image: polinux/stress
        command: ["stress"]
        args: ["--vm", "1", "--vm-bytes", "150M", "--vm-hang", "1"]
        resources:
          requests: {memory: 50Mi}
          limits: {memory: 100Mi}
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: analytics, namespace: res-4}
spec:
  replicas: 2
  selector:
    matchLabels: {app: analytics}
  template:
    metadata:
      labels: {app: analytics}
    spec:
      containers:
      - name: analytics
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo crunching numbers; sleep 20; done"]
        resources:
          requests: {cpu: "64"}
          limits: {cpu: "64"}
EOF
setup_done
