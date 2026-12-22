#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=svc-3
expect "Deployment inventory not modified"           "$(jp $NS deploy/inventory '{.metadata.generation}')" "$(cat "$QDATA/.gen" 2>/dev/null)"
expect "inventory-svc still listens on port 80"      "$(jp $NS svc/inventory-svc '{.spec.ports[0].port}')" "80"
expect_match "inventory-svc targetPort → 8080 / http" "$(jp $NS svc/inventory-svc '{.spec.ports[0].targetPort}')" '^(8080|http)$'
expect "inventory-metrics has 2 ready endpoints"     "$(ready_endpoints $NS inventory-metrics)" "2"
expect_match "inventory-metrics targetPort → 9100 / metrics" "$(jp $NS svc/inventory-metrics '{.spec.ports[0].targetPort}')" '^(9100|metrics)$'
expect_match "http://inventory-svc:80 → app page"    "$(http_probe $NS http://inventory-svc:80)" 'inventory app'
expect_match "http://inventory-metrics:9100 → metrics" "$(http_probe $NS http://inventory-metrics:9100)" 'items_total 1337'
summary
