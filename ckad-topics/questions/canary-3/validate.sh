#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=canary-3
expect "shop-canary not modified"              "$(jp $NS deploy/shop-canary '{.metadata.generation}')" "$(cat "$QDATA/.gen" 2>/dev/null)"
check  "shop-canary still running (1 replica)" deploy_ready $NS shop-canary
expect "shop-svc has 3 ready endpoints"        "$(ready_endpoints $NS shop-svc)" "3"
expect_no_match "no canary Pod is an endpoint" "$(endpoint_pods $NS shop-svc | tr '\n' ' ')" 'shop-canary'
S=$(sample_versions $NS http://shop-svc 25)
expect_ge "requests are answered by v1"        "$(echo "$S" | grep -c 'version: v1')" 20
expect "no request reaches v2-broken"          "$(echo "$S" | grep -c 'v2-broken')" "0"
summary
