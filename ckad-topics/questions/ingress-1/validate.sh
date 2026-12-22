#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=ingress-1; I=ingress/web-ingress
R='{.spec.rules[?(@.host=="web.ckad.local")].http.paths[?(@.path=="/")]'
check  "Ingress web-ingress exists"         exists $NS $I
expect "ingressClassName = nginx"           "$(jp $NS $I '{.spec.ingressClassName}')" "nginx"
expect "rule for host web.ckad.local"       "$(jp $NS $I '{.spec.rules[*].host}')" "web.ckad.local"
expect "path / has pathType Prefix"         "$(jp $NS $I "$R.pathType}")" "Prefix"
expect "backend service = web-svc"          "$(jp $NS $I "$R.backend.service.name}")" "web-svc"
expect "backend port = 80"                  "$(jp $NS $I "$R.backend.service.port.number}")" "80"
expect_ge "web-svc has ready endpoints"     "$(ready_endpoints $NS web-svc)" 1
ingress_e2e "curl -H 'Host: web.ckad.local' via controller" web.ckad.local / 'Welcome to nginx'
summary
