#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

track() {
  spec "deploy/$1" '
    .spec.replicas == $count and .spec.selector.matchLabels.track == $track
    and .spec.template.metadata.labels.app == "web" and .spec.template.metadata.labels.track == $track
    and any(.spec.template.spec.containers[]; .image == $image)' \
    --argjson count "$2" --arg track "$3" --arg image "$4" && ready_deployment "$1"
}
check "Three Ready stable replicas" track main 3 stable nginx:1.14
check "One Ready canary replica" track canary 1 canary nginx:1.16
check "Service selects app=web on port 80" spec svc/web '
  .spec.selector == {"app":"web"} and any(.spec.ports[]; .port == 80 and .protocol == "TCP")'
check "Four distinct Ready Pod endpoints listening on port 80" service_endpoints web 80 4
score
