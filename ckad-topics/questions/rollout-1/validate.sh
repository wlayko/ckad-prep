#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rollout-1; D=deploy/webapp
expect "container nginx image nginx:1.25-alpine"  "$(jp $NS $D '{.spec.template.spec.containers[?(@.name=="nginx")].image}')" "nginx:1.25-alpine"
expect "change-cause annotation"                  "$(jp $NS $D '{.metadata.annotations.kubernetes\.io/change-cause}')" "upgrade to nginx 1.25"
expect "deployment is at revision 2"              "$(jp $NS $D '{.metadata.annotations.deployment\.kubernetes\.io/revision}')" "2"
check  "rollout complete (3/3 updated + available)" deploy_ready $NS webapp
check  "history.txt contains revision 1 change-cause" grep -q 'initial release nginx 1.24' "$QDATA/history.txt"
check  "history.txt contains the new change-cause"   grep -q 'upgrade to nginx 1.25' "$QDATA/history.txt"
summary
