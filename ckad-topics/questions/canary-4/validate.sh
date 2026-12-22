#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=canary-4
check_not "checkout-canary deleted"            exists $NS deploy/checkout-canary
expect "checkout-stable VERSION=v2"            "$(jp $NS deploy/checkout-stable '{.spec.template.spec.containers[0].env[?(@.name=="VERSION")].value}')" "v2"
expect "checkout-stable 4 replicas"            "$(jp $NS deploy/checkout-stable '{.spec.replicas}')" "4"
check  "checkout-stable rolled out"            deploy_ready $NS checkout-stable
expect "checkout-svc has 4 ready endpoints"    "$(ready_endpoints $NS checkout-svc)" "4"
S=$(sample_versions $NS http://checkout-svc 20)
expect_ge "responses come from v2"             "$(echo "$S" | grep -c 'version: v2')" 15
expect "no response from v1"                   "$(echo "$S" | grep -c 'version: v1')" "0"
summary
