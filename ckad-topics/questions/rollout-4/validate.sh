#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rollout-4; D=deploy/frontend; C='{.spec.template.spec.containers[?(@.name=="nginx")]'
expect "image nginx:1.25-alpine"            "$(jp $NS $D "$C.image}")" "nginx:1.25-alpine"
expect "env FEATURE_FLAG=new-ui"            "$(jp $NS $D "$C.env[?(@.name==\"FEATURE_FLAG\")].value}")" "new-ui"
expect_cpu "requests.cpu 50m"               "$(jp $NS $D "$C.resources.requests.cpu}")" "50m"
expect_mem "requests.memory 64Mi"           "$(jp $NS $D "$C.resources.requests.memory}")" "64Mi"
expect_match "Deployment is not paused"     "$(jp $NS $D '{.spec.paused}')" '^(false)?$'
expect "exactly one new revision (revision 2)" "$(jp $NS $D '{.metadata.annotations.deployment\.kubernetes\.io/revision}')" "2"
check  "rollout complete"                   deploy_ready $NS frontend
summary
