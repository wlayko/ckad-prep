#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
k create configmap pages --from-literal=ready=ready
k create -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata: {name: web}
spec:
  selector: {matchLabels: {app: web}}
  template:
    metadata: {labels: {app: web}}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports: [{name: http, containerPort: 80}]
        volumeMounts: [{name: pages, mountPath: /usr/share/nginx/html, readOnly: true}]
      volumes:
      - name: pages
        configMap: {name: pages}
YAML
k rollout status deploy/web --timeout=120s
