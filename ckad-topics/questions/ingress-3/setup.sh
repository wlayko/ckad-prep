#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns ingress-3
make_qdata
kapply <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: blog, namespace: ingress-3}
spec:
  replicas: 2
  selector:
    matchLabels: {app: blog}
  template:
    metadata:
      labels: {app: blog}
    spec:
      containers:
      - name: blog
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata: {name: blog-service, namespace: ingress-3}
spec:
  selector: {app: blog-app}
  ports:
  - port: 8080
    targetPort: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: blog-ingress, namespace: ingress-3}
spec:
  ingressClassName: nginx
  rules:
  - host: blog.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: blog-svc
            port:
              number: 80
EOF
cat > "$QDATA/blog-admin.yaml" <<'EOF'
apiVersion: networking.k8s.io/v1beta1
kind: Ingress
metadata:
  name: blog-admin
  namespace: ingress-3
spec:
  ingressClassName: nginx
  rules:
  - host: admin.blog.ckad.local
    http:
      paths:
      - path: /admin
        backend:
          serviceName: blog-service
          servicePort: 8080
EOF
wait_deploy ingress-3 blog
setup_done
