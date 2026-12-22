#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=ingress-5
R='{.spec.rules[?(@.host=="catalog.ckad.local")].http.paths[?(@.path=="/products")]'
section "Service"
expect "catalog-svc type ClusterIP"          "$(jp $NS svc/catalog-svc '{.spec.type}')" "ClusterIP"
expect "catalog-svc port 80 → 8080"          "$(jp $NS svc/catalog-svc '{.spec.ports[0].port}->{.spec.ports[0].targetPort}')" "80->8080"
expect "catalog-svc has 2 ready endpoints"   "$(ready_endpoints $NS catalog-svc)" "2"
expect_match "catalog-svc answers in-cluster" "$(http_probe $NS http://catalog-svc.ingress-5.svc.cluster.local)" 'catalog: 42 products'
section "Ingress"
expect "ingressClassName nginx"              "$(jp $NS ingress/catalog '{.spec.ingressClassName}')" "nginx"
expect "/products pathType Prefix"           "$(jp $NS ingress/catalog "$R.pathType}")" "Prefix"
expect "/products → catalog-svc:80"          "$(jp $NS ingress/catalog "$R.backend.service.name}:$R.backend.service.port.number}")" "catalog-svc:80"
section "Saved output"
expect_match "curl.txt contains the response" "$(file_text "$QDATA/curl.txt")" 'catalog: 42 products'
summary
