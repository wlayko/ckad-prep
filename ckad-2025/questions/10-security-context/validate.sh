#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "worker has the required container security context" spec deploy/worker '
  any(.spec.template.spec.containers[]; .name == "worker" and .image == "busybox:1.36"
    and .securityContext.runAsUser == 1000 and .securityContext.readOnlyRootFilesystem == true)'
check "Updated Deployment is Ready" ready_deployment worker
check "Process runs as UID 1000 on a read-only root mount" k exec deploy/worker -c worker -- sh -c \
  '[ "$(id -u)" = 1000 ] && awk '\''$2 == "/" && $4 ~ /(^|,)ro(,|$)/ {found=1} END {exit !found}'\'' /proc/mounts'
score
