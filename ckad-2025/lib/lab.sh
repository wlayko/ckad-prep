#!/usr/bin/env bash
# Sourced directly by each question script. Paths work from any directory.
set -euo pipefail
LAB=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
ID=$(basename "$(dirname "${BASH_SOURCE[1]}")")
NS=ckad25-${ID%%-*}
WORK="$LAB/work/$ID"
OWNER=ckad-practice-pack
pass_count=0
fail_count=0

die() { echo "$*" >&2; exit 1; }
k() { kubectl --namespace "$NS" "$@"; }

# Atomic creation refuses a pre-existing namespace, including another lab's.
create_namespace() {
  kubectl create -f - <<YAML
apiVersion: v1
kind: Namespace
metadata:
  name: $NS
  labels: {$OWNER: "$ID"}
YAML
}
delete_namespace() {
  local namespace
  namespace=$(kubectl get namespace "$NS" --ignore-not-found -o json) || return 1
  [[ -n "$namespace" ]] || return 0
  jq -e --arg key "$OWNER" --arg id "$ID" '.metadata.labels[$key] == $id' <<< "$namespace" >/dev/null ||
    die "Namespace $NS lacks the expected $OWNER=$ID label. Check its ownership before cleanup."
  kubectl delete namespace "$NS" --wait=true --timeout=180s
}
ready_deployment() {
  k rollout status "deployment/$1" --timeout=120s &&
    k get "deployment/$1" -o json | jq -e '
      .spec.replicas > 0 and .status.observedGeneration == .metadata.generation
      and .status.readyReplicas == .spec.replicas and .status.updatedReplicas == .spec.replicas'
}
check() {
  local title=$1
  shift
  if "$@" >/dev/null; then
    echo "PASS  $title"; pass_count=$((pass_count+1))
  else
    echo "FAIL  $title"; fail_count=$((fail_count+1))
  fi
}
spec() {
  local resource=$1 expression=$2
  shift 2
  k get "$resource" -o json | jq -e "$@" "$expression"
}
service_endpoints() {
  local service=$1 port=$2 count=$3
  k get endpointslices -l "kubernetes.io/service-name=$service" -o json |
    jq -e --argjson port "$port" --argjson count "$count" '
      [.items[] | select(any(.ports[]?; .port == $port and .protocol == "TCP"))
       | .endpoints[]? | select(.conditions.ready == true and .targetRef.kind == "Pod")
       | .targetRef.uid] | unique | length == $count'
}
score() {
  echo "$ID: $pass_count/$((pass_count+fail_count)) checks passed"
  (( fail_count == 0 && pass_count > 0 ))
}
