#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=svc-2
expect "Service payments-svc not modified"           "$(jp $NS svc/payments-svc '{.metadata.resourceVersion}')" "$(cat "$QDATA/.svc-rv" 2>/dev/null)"
check  "Pod legacy-payments still exists"            exists $NS pod/legacy-payments
check  "Deployment payments rolled out"              deploy_ready $NS payments
expect "payments-svc has exactly 2 ready endpoints"  "$(ready_endpoints $NS payments-svc)" "2"
EP=$(endpoint_pods $NS payments-svc | tr '\n' ' ')
expect_no_match "legacy-payments is NOT an endpoint" "$EP" 'legacy-payments'
expect_match "endpoints are payments-* Pods"         "$EP" '^payments-[a-z0-9]+-[a-z0-9]+ payments-'
OUT=$(run_probe $NS "" sh -c 'for i in 1 2 3 4 5 6 7 8; do wget -qO- -T 3 http://payments-svc:8080; done')
expect_no_match "8 requests never hit LEGACY"        "$OUT" 'LEGACY'
expect_match "requests are served by payments v2"    "$OUT" 'payments v2'
summary
