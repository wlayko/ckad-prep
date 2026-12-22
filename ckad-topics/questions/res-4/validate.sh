#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=res-4
M='{.spec.template.spec.containers[0].resources'
section "memory-hog"
expect_mem "memory request 128Mi"          "$(jp $NS deploy/memory-hog "$M.requests.memory}")" 128Mi
expect_mem "memory limit 256Mi"            "$(jp $NS deploy/memory-hog "$M.limits.memory}")" 256Mi
expect_match "command unchanged (150M)"    "$(jp $NS deploy/memory-hog '{.spec.template.spec.containers[0].args}')" '150M'
check  "memory-hog available"              deploy_ready $NS memory-hog
sleep 5
P=$(pod_of $NS app=memory-hog)
expect "current memory-hog pod has 0 restarts" "$(jp $NS "pod/$P" '{.status.containerStatuses[0].restartCount}')" "0"
section "analytics"
expect_cpu "cpu request 100m"              "$(jp $NS deploy/analytics "$M.requests.cpu}")" 100m
expect_cpu "cpu limit 200m"                "$(jp $NS deploy/analytics "$M.limits.cpu}")" 200m
check  "analytics available (2/2)"         deploy_ready $NS analytics
expect "no Pending pods left"              "$(kubectl -n $NS get pods --field-selector=status.phase=Pending --no-headers 2>/dev/null | wc -l | tr -d ' ')" "0"
summary
