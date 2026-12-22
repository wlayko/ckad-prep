#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"
NS=team1

check "team1 has its exercise label" spec namespace/team1 '.metadata.labels["ckad-practice-pack"] == "05-quota"'
check "Quota caps Pods at two" spec resourcequotas 'any(.items[]; .spec.hard.pods == "2" and
  (.spec.scopes // []) == [] and (.spec.scopeSelector // {}) == {})'
check "LimitRange sets the required container defaults and maximum" spec limitranges '
  def memory($m): . == ($m|tostring)+"Mi" or . == ($m*1048576|tostring) or . == ($m*1024|tostring)+"Ki";
  any(.items[].spec.limits[]; .type == "Container" and .defaultRequest.cpu == "100m" and
    .default.cpu == "200m" and (.default.memory|memory(128)) and (.max.memory|memory(256)))'
admission() {
  k run "quota-check-$RANDOM" --image=busybox:1.36 --restart=Never --dry-run=server -o json | jq -e '
    .spec.containers[0].resources | .requests.cpu == "100m" and .limits.cpu == "200m" and
    (.limits.memory == "128Mi" or .limits.memory == "134217728" or .limits.memory == "131072Ki")'
}
check "Admission applies the default resources to a new Pod" admission
score
