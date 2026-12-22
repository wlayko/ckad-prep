#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

policy() {
  spec "networkpolicy/$1" '
    .spec.podSelector == {"matchLabels":{"app":"db","tier":"backend"}}
    and .spec.policyTypes == ["Ingress"]
    and .spec.ingress == [{"from":[{"podSelector":{"matchLabels":$labels}}]}]' \
    --argjson labels "$2"
}
check "Exactly two policies are active" spec networkpolicies '(.items | length) == 2'
check "Database permits the frontend API Pods" policy policy-c '{"app":"api","tier":"frontend"}'
check "Database permits monitoring Pods" policy policy-b '{"role":"monitor"}'
score
