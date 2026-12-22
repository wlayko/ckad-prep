#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=ingress-3
R='{.spec.rules[?(@.host=="blog.ckad.local")].http.paths[?(@.path=="/")]'
section "blog-ingress + Service"
expect "blog-ingress backend service = blog-service" "$(jp $NS ingress/blog-ingress "$R.backend.service.name}")" "blog-service"
expect "blog-ingress backend port = 8080"            "$(jp $NS ingress/blog-ingress "$R.backend.service.port.number}")" "8080"
expect "Service blog-service still has port 8080"    "$(jp $NS svc/blog-service '{.spec.ports[0].port}')" "8080"
expect "blog-service has 2 ready endpoints"          "$(ready_endpoints $NS blog-service)" "2"
expect_match "http://blog-service:8080 serves nginx" "$(http_probe $NS http://blog-service:8080)" 'Welcome to nginx'
ingress_e2e "curl via controller for blog.ckad.local" blog.ckad.local / 'Welcome to nginx'
section "blog-admin manifest"
check  "blog-admin.yaml applies (server dry-run)"    kubectl apply --dry-run=server -f "$QDATA/blog-admin.yaml"
A='{.spec.rules[?(@.host=="admin.blog.ckad.local")].http.paths[?(@.path=="/admin")]'
expect "blog-admin /admin pathType Prefix"           "$(jp $NS ingress/blog-admin "$A.pathType}")" "Prefix"
expect "blog-admin → blog-service:8080"              "$(jp $NS ingress/blog-admin "$A.backend.service.name}:$A.backend.service.port.number}")" "blog-service:8080"
summary
