#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=res-2; R='{.spec.template.spec.containers[?(@.name=="worker")].resources'
expect "ResourceQuota team-quota unchanged (requests.cpu 1)" "$(jp $NS resourcequota/team-quota '{.spec.hard.requests\.cpu}')" "1"
expect_cpu "requests.cpu = 250m (1 / 4)"        "$(jp $NS deploy/worker "$R.requests.cpu}")" 250m
expect_mem "requests.memory = 256Mi (1Gi / 4)"  "$(jp $NS deploy/worker "$R.requests.memory}")" 256Mi
expect_cpu "limits.cpu = 500m (2 / 4)"          "$(jp $NS deploy/worker "$R.limits.cpu}")" 500m
expect_mem "limits.memory = 512Mi (2Gi / 4)"    "$(jp $NS deploy/worker "$R.limits.memory}")" 512Mi
expect "replicas still 4"                       "$(jp $NS deploy/worker '{.spec.replicas}')" "4"
WAIT=60s check "all 4 replicas available"       deploy_ready $NS worker
summary
