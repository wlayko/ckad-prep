#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=ingress-4; I=ingress/portal
rule() { jp $NS $I "{.spec.rules[?(@.host==\"$1\")].http.paths[?(@.path==\"/\")].$2}"; }
section "TLS secret"
expect "ckad-tls is type kubernetes.io/tls"     "$(jp $NS secret/ckad-tls '{.type}')" "kubernetes.io/tls"
expect "ckad-tls contains the given cert"       "$(secret_val $NS ckad-tls tls.crt)" "$(cat "$QDATA/tls.crt" 2>/dev/null)"
section "Ingress portal"
expect "ingressClassName = nginx"               "$(jp $NS $I '{.spec.ingressClassName}')" "nginx"
expect "www.ckad.local / → main-svc:80"         "$(rule www.ckad.local backend.service.name):$(rule www.ckad.local backend.service.port.number)" "main-svc:80"
expect "www.ckad.local pathType Prefix"         "$(rule www.ckad.local pathType)" "Prefix"
expect "docs.ckad.local / → docs-svc:80"        "$(rule docs.ckad.local backend.service.name):$(rule docs.ckad.local backend.service.port.number)" "docs-svc:80"
expect_set "TLS hosts = www + docs"             "$(jp $NS $I '{.spec.tls[*].hosts[*]}')" "www.ckad.local docs.ckad.local"
expect_set "TLS secret = ckad-tls"              "$(jp $NS $I '{.spec.tls[*].secretName}')" "ckad-tls"
expect "defaultBackend = fallback-svc:80"       "$(jp $NS $I '{.spec.defaultBackend.service.name}:{.spec.defaultBackend.service.port.number}')" "fallback-svc:80"
expect "annotation ssl-redirect = \"true\""     "$(jp $NS $I '{.metadata.annotations.nginx\.ingress\.kubernetes\.io/ssl-redirect}')" "true"
summary
