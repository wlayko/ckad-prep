#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
mkdir -p "$WORK"
k run db --image=nginx:1.27-alpine --labels=app=db,tier=backend
k run api --image=busybox:1.36 --labels=app=api,tier=frontend --command -- sleep 86400
k run monitor --image=busybox:1.36 --labels=role=monitor --command -- sleep 86400
k run other --image=busybox:1.36 --labels=app=batch,tier=frontend --command -- sleep 86400

candidate() {
  cat > "$WORK/$1.yaml" <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: $1
  namespace: $NS
spec:
  podSelector:
    matchLabels: {$2}
  policyTypes: [Ingress]
  ingress:
  - from:
    - podSelector:
        matchLabels: {$3}
YAML
}
candidate policy-a "app: db, tier: backend" "tier: frontend"
candidate policy-b "app: db, tier: backend" "role: monitor"
candidate policy-c "app: db, tier: backend" "app: api, tier: frontend"
candidate policy-d "app: api, tier: frontend" "app: db, tier: backend"
echo "Candidates: $WORK"
