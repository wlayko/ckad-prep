#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
k create -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: web}
spec:
  containers:
  - name: app
    image: nginx:1.27-alpine
    env:
    - {name: USERNAME, value: admin}
    - {name: PASSWORD, value: admin123}
YAML
k wait --for=condition=Ready pod/web --timeout=120s
