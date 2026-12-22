#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rbac-3
kapply <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata: {name: log-shipper, namespace: rbac-3}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: log-reader, namespace: rbac-3}
rules:
- apiGroups: ["apps"]
  resources: ["pod"]
  verbs: ["get"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: {name: log-reader-binding, namespace: rbac-3}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: Role, name: log-reader}
subjects:
- kind: ServiceAccount
  name: log-shiper
  namespace: default
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: log-shipper, namespace: rbac-3}
spec:
  replicas: 1
  selector:
    matchLabels: {app: log-shipper}
  template:
    metadata:
      labels: {app: log-shipper}
    spec:
      serviceAccountName: log-shipper
      containers:
      - name: shipper
        image: curlimages/curl:8.5.0
        command:
        - sh
        - -c
        - |
          SA=/var/run/secrets/kubernetes.io/serviceaccount
          API=https://kubernetes.default.svc/api/v1/namespaces/rbac-3
          while true; do
            T=$(cat $SA/token)
            c1=$(curl -s -o /dev/null -w '%{http_code}' --cacert $SA/ca.crt -H "Authorization: Bearer $T" $API/pods)
            echo "$(date +%T) list pods -> HTTP $c1"
            sleep 5
          done
EOF
wait_deploy rbac-3 log-shipper
setup_done
