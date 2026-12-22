#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=ingress-2; I=ingress/store-ingress
H='{.spec.rules[?(@.host=="store.ckad.local")].http.paths'
check  "Ingress store-ingress exists"          exists $NS $I
expect "ingressClassName = nginx"              "$(jp $NS $I '{.spec.ingressClassName}')" "nginx"
section "/api"
expect "/api pathType Prefix"                  "$(jp $NS $I "$H[?(@.path==\"/api\")].pathType}")" "Prefix"
expect "/api → api-svc"                        "$(jp $NS $I "$H[?(@.path==\"/api\")].backend.service.name}")" "api-svc"
expect "/api → port number 8080"               "$(jp $NS $I "$H[?(@.path==\"/api\")].backend.service.port.number}")" "8080"
section "/shop/checkout"
expect "/shop/checkout pathType Exact"         "$(jp $NS $I "$H[?(@.path==\"/shop/checkout\")].pathType}")" "Exact"
expect "/shop/checkout → shop-svc"             "$(jp $NS $I "$H[?(@.path==\"/shop/checkout\")].backend.service.name}")" "shop-svc"
expect "/shop/checkout → port name web"        "$(jp $NS $I "$H[?(@.path==\"/shop/checkout\")].backend.service.port.name}")" "web"
summary
