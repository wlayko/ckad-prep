#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rollout-3
section "api"
expect "strategy RollingUpdate"            "$(jp $NS deploy/api '{.spec.strategy.type}')" "RollingUpdate"
expect "maxSurge 1"                        "$(jp $NS deploy/api '{.spec.strategy.rollingUpdate.maxSurge}')" "1"
expect "maxUnavailable 0"                  "$(jp $NS deploy/api '{.spec.strategy.rollingUpdate.maxUnavailable}')" "0"
expect "minReadySeconds 5"                 "$(jp $NS deploy/api '{.spec.minReadySeconds}')" "5"
expect "revisionHistoryLimit 5"            "$(jp $NS deploy/api '{.spec.revisionHistoryLimit}')" "5"
expect "image nginx:1.25-alpine"           "$(jp $NS deploy/api '{.spec.template.spec.containers[0].image}')" "nginx:1.25-alpine"
check  "api rolled out"                    deploy_ready $NS api
section "legacy-batch"
expect "strategy Recreate"                 "$(jp $NS deploy/legacy-batch '{.spec.strategy.type}')" "Recreate"
expect "image nginx:1.25-alpine"           "$(jp $NS deploy/legacy-batch '{.spec.template.spec.containers[0].image}')" "nginx:1.25-alpine"
check  "legacy-batch rolled out"           deploy_ready $NS legacy-batch
summary
