#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=canary-1
section "Deployments"
expect "web-stable still 4 replicas"           "$(jp $NS deploy/web-stable '{.spec.replicas}')" "4"
expect "web-canary 1 replica"                  "$(jp $NS deploy/web-canary '{.spec.replicas}')" "1"
expect "web-canary pod labels app=web,track=canary" "$(jp $NS deploy/web-canary '{.spec.template.metadata.labels.app},{.spec.template.metadata.labels.track}')" "web,canary"
expect "web-canary env VERSION=v2"             "$(jp $NS deploy/web-canary '{.spec.template.spec.containers[0].env[?(@.name=="VERSION")].value}')" "v2"
check  "web-canary is available"               deploy_ready $NS web-canary
section "Service"
expect "web-svc selector is only app=web"      "$(jp $NS svc/web-svc '{.spec.selector}' | tr -d ' ')" '{"app":"web"}'
expect "web-svc has 5 ready endpoints"         "$(ready_endpoints $NS web-svc)" "5"
S=$(sample_versions $NS http://web-svc 40)
expect_ge "v1 answers (stable)"                "$(echo "$S" | grep -c 'version: v1')" 1
expect_ge "v2 answers (canary)"                "$(echo "$S" | grep -c 'version: v2')" 1
summary
