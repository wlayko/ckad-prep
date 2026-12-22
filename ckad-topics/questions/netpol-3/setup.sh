#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns netpol-3
make_qdata
web_pod netpol-3 web     app=web     80 "web ok"
web_pod netpol-3 storage app=storage 80 "storage ok"
web_pod netpol-3 db      app=db      80 "db ok"
sleep_pod netpol-3 newpod app=newpod
for p in web storage db; do kubectl -n netpol-3 expose pod $p --name=$p-svc --port=80 >/dev/null; done
kapply <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: default-deny-all, namespace: netpol-3}
spec:
  podSelector: {}
  policyTypes: [Ingress, Egress]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: allow-dns, namespace: netpol-3}
spec:
  podSelector: {}
  policyTypes: [Egress]
  egress:
  - ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: web-ingress, namespace: netpol-3}
spec:
  podSelector:
    matchLabels: {app: web}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {web-access: "true"}
    ports:
    - {protocol: TCP, port: 80}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: storage-ingress, namespace: netpol-3}
spec:
  podSelector:
    matchLabels: {app: storage}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {storage-access: "true"}
    ports:
    - {protocol: TCP, port: 80}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: db-ingress, namespace: netpol-3}
spec:
  podSelector:
    matchLabels: {app: db}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {db-access: "true"}
    ports:
    - {protocol: TCP, port: 80}
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: client-egress, namespace: netpol-3}
spec:
  podSelector:
    matchLabels: {role: client}
  policyTypes: [Egress]
  egress:
  - to:
    - podSelector:
        matchLabels: {app: web}
    - podSelector:
        matchLabels: {app: storage}
    - podSelector:
        matchLabels: {app: db}
    ports:
    - {protocol: TCP, port: 80}
EOF
kubectl -n netpol-3 get netpol -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.resourceVersion} {end}' > "$QDATA/.netpol-rv"
for p in web storage db newpod; do wait_pod netpol-3 $p; done
setup_done
