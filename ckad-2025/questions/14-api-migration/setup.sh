#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
mkdir -p "$WORK"
cat > "$WORK/legacy.yaml" <<YAML
apiVersion: extensions/v1beta1
kind: Deployment
metadata: {name: legacy, namespace: $NS}
spec:
  replicas: 2
  paused: "false"
  rollbackTo: {revision: 0}
  template:
    metadata: {labels: {app: legacy}}
    spec:
      containers:
      - {name: web, image: 'nginx:1.27-alpine'}
YAML
echo "Manifest: $WORK/legacy.yaml"
