#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
k create -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: main}
spec:
  replicas: 3
  selector:
    matchLabels: {app: web, track: stable}
  template:
    metadata:
      labels: {app: web, track: stable}
    spec:
      containers:
      - {name: nginx, image: 'nginx:1.14', ports: [{containerPort: 80}]}
---
apiVersion: v1
kind: Service
metadata: {name: web}
spec:
  selector: {app: web, track: stable}
  ports: [{port: 80, targetPort: 80}]
YAML
k rollout status deploy/main --timeout=120s
