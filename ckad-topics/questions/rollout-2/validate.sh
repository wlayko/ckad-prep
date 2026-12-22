#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rollout-2; D=deploy/checkout
expect "image is nginx:1.24-alpine (release 2.0)"   "$(jp $NS $D '{.spec.template.spec.containers[0].image}')" "nginx:1.24-alpine"
check  "rollout complete (3/3 available)"           deploy_ready $NS checkout
expect "no Pods stuck in image pull"                "$(kubectl -n $NS get pods --no-headers 2>/dev/null | grep -Ec 'ErrImagePull|ImagePullBackOff')" "0"
expect "revision.txt = 2"                           "$(file_text "$QDATA/revision.txt")" "2"
expect "old revision 2 was reused (now revision 5)" "$(jp $NS $D '{.metadata.annotations.deployment\.kubernetes\.io/revision}')" "5"
summary
