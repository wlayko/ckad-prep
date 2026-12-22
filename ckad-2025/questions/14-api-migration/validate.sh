#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

wanted='
  .apiVersion == "apps/v1" and .kind == "Deployment" and .metadata.name == "legacy" and
  .metadata.namespace == $ns and .spec.replicas == 2 and (.spec | has("rollbackTo") | not) and
  (.spec.paused // false) == false and .spec.selector.matchLabels.app == "legacy" and
  .spec.template.metadata.labels.app == "legacy" and
  any(.spec.template.spec.containers[]; .name == "web" and .image == "nginx:1.27-alpine")'
valid_file() {
  k apply --dry-run=server --validate=strict -f "$WORK/legacy.yaml" -o json | jq -e --arg ns "$NS" "$wanted"
}
check "Edited file passes strict validation with the required Deployment spec" valid_file
check "Migrated Deployment exists in the cluster" spec deploy/legacy "$wanted" --arg ns "$NS"
check "Both updated replicas are Ready" ready_deployment legacy
score
