#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=init-2
expect "Deployment orders-app not modified"     "$(jp $NS deploy/orders-app '{.metadata.generation}')" "$(cat "$QDATA/.gen" 2>/dev/null)"
check  "Service orders-db-svc exists"           exists $NS svc/orders-db-svc
expect "orders-db-svc port 5432"                "$(jp $NS svc/orders-db-svc '{.spec.ports[0].port}')" "5432"
expect_ge "orders-db-svc has a ready endpoint"  "$(ready_endpoints $NS orders-db-svc)" 1
WAIT=60s check "orders-app 2/2 available"       deploy_ready $NS orders-app
summary
