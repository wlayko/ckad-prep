#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=svc-4
section "cache-svc"
expect "type ClusterIP"                         "$(jp $NS svc/cache-svc '{.spec.type}')" "ClusterIP"
expect "port http: 80 → targetPort http"         "$(jp $NS svc/cache-svc '{.spec.ports[?(@.name=="http")].port}->{.spec.ports[?(@.name=="http")].targetPort}')" "80->http"
expect "port metrics: 9090 → targetPort metrics" "$(jp $NS svc/cache-svc '{.spec.ports[?(@.name=="metrics")].port}->{.spec.ports[?(@.name=="metrics")].targetPort}')" "9090->metrics"
expect "3 ready endpoints"                       "$(ready_endpoints $NS cache-svc)" "3"
expect_match "cache-svc:80 answers"              "$(http_probe $NS http://cache-svc:80)" '^cache '
expect_match "cache-svc:9090 answers metrics"    "$(http_probe $NS http://cache-svc:9090)" 'cache_hits'
section "cache-headless"
expect "clusterIP None (headless)"               "$(jp $NS svc/cache-headless '{.spec.clusterIP}')" "None"
expect "headless has 3 ready endpoints"          "$(ready_endpoints $NS cache-headless)" "3"
section "endpoints.txt"
expect_set "endpoints.txt lists the 3 endpoint IPs" "$(cat "$QDATA/endpoints.txt" 2>/dev/null | tr -s ' ,' '\n')" "$(endpoint_ips $NS cache-svc)"
summary
