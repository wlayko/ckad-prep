#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns rbac-5
kapply <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata: {name: metrics-agent, namespace: rbac-5}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: role-a, namespace: rbac-5}
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: role-b, namespace: rbac-5}
rules:
- apiGroups: [""]
  resources: ["pods", "services", "endpoints"]
  verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: role-c, namespace: rbac-5}
rules:
- apiGroups: ["*"]
  resources: ["*"]
  verbs: ["*"]
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: metrics-agent, namespace: rbac-5}
spec:
  replicas: 1
  selector:
    matchLabels: {app: metrics-agent}
  template:
    metadata:
      labels: {app: metrics-agent}
    spec:
      containers:
      - name: agent
        image: curlimages/curl:8.5.0
        command:
        - sh
        - -c
        - |
          SA=/var/run/secrets/kubernetes.io/serviceaccount
          API=https://kubernetes.default.svc/api/v1/namespaces/rbac-5
          while true; do
            T=$(cat $SA/token)
            p=$(curl -s -o /dev/null -w '%{http_code}' --cacert $SA/ca.crt -H "Authorization: Bearer $T" $API/pods)
            s=$(curl -s -o /dev/null -w '%{http_code}' --cacert $SA/ca.crt -H "Authorization: Bearer $T" $API/services)
            echo "$(date +%T) pods -> HTTP $p | services -> HTTP $s"
            sleep 5
          done
EOF
wait_deploy rbac-5 metrics-agent
setup_done
