#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "Original image and two replicas restored" spec deploy/web '
  .spec.replicas == 2 and any(.spec.template.spec.containers[]; .name == "nginx" and .image == "nginx:1.22")'
check "Restored rollout is Ready" ready_deployment web
history() {
  local uid revision
  uid=$(k get deploy/web -o jsonpath='{.metadata.uid}') || return 1
  revision=$(k get deploy/web -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}') || return 1
  spec replicasets '
    [.items[] | select(any(.metadata.ownerReferences[]?; .uid == $uid and .controller == true))] |
    any(.[]; any(.spec.template.spec.containers[]; .name == "nginx" and .image == "nginx:1.23")
      and .spec.replicas == 0 and (.metadata.annotations["deployment.kubernetes.io/revision"] | tonumber) < $rev)
    and any(.[]; any(.spec.template.spec.containers[]; .name == "nginx" and .image == "nginx:1.22")
      and .status.readyReplicas == 2 and (.metadata.annotations["deployment.kubernetes.io/revision"] | tonumber) == $rev)
    and $rev >= 3' --arg uid "$uid" --argjson rev "$revision"
}
check "History shows nginx:1.23 before the restored revision" history
score
