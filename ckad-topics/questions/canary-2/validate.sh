#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=canary-2
expect "Service api-svc not modified"          "$(jp $NS svc/api-svc '{.metadata.resourceVersion}')" "$(cat "$QDATA/.svc-rv" 2>/dev/null)"
expect "api-v1 scaled to 7"                    "$(jp $NS deploy/api-v1 '{.spec.replicas}')" "7"
expect "api-v2 has 3 replicas"                 "$(jp $NS deploy/api-v2 '{.spec.replicas}')" "3"
expect "api-v2 pod labels app=api,version=v2"  "$(jp $NS deploy/api-v2 '{.spec.template.metadata.labels.app},{.spec.template.metadata.labels.version}')" "api,v2"
expect "api-v2 env VERSION=v2"                 "$(jp $NS deploy/api-v2 '{.spec.template.spec.containers[0].env[?(@.name=="VERSION")].value}')" "v2"
check  "api-v1 rolled out"                     deploy_ready $NS api-v1
check  "api-v2 rolled out"                     deploy_ready $NS api-v2
expect "api-svc has 10 ready endpoints"        "$(ready_endpoints $NS api-svc)" "10"
expect_ge "v2 receives traffic"                "$(sample_versions $NS http://api-svc 30 | grep -c 'version: v2')" 1
summary
