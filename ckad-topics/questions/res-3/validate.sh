#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=res-3; L='{.spec.limits[?(@.type=="Container")]'
section "LimitRange"
expect_cpu "default limit cpu 500m"         "$(jp $NS limitrange/container-defaults "$L.default.cpu}")" 500m
expect_mem "default limit memory 256Mi"     "$(jp $NS limitrange/container-defaults "$L.default.memory}")" 256Mi
expect_cpu "defaultRequest cpu 100m"        "$(jp $NS limitrange/container-defaults "$L.defaultRequest.cpu}")" 100m
expect_mem "defaultRequest memory 64Mi"     "$(jp $NS limitrange/container-defaults "$L.defaultRequest.memory}")" 64Mi
expect_cpu "max cpu 1"                      "$(jp $NS limitrange/container-defaults "$L.max.cpu}")" 1
expect_mem "max memory 512Mi"               "$(jp $NS limitrange/container-defaults "$L.max.memory}")" 512Mi
section "ResourceQuota"
Qh() { jp $NS resourcequota/res-3-quota "{.spec.hard.$1}"; }
expect     "pods 5"                         "$(Qh pods)" "5"
expect_cpu "requests.cpu 2"                 "$(Qh 'requests\.cpu')" 2
expect_mem "requests.memory 2Gi"            "$(Qh 'requests\.memory')" 2Gi
expect_cpu "limits.cpu 4"                   "$(Qh 'limits\.cpu')" 4
expect_mem "limits.memory 4Gi"              "$(Qh 'limits\.memory')" 4Gi
section "Pods"
expect_cpu "defaults-test got limit cpu 500m"      "$(jp $NS pod/defaults-test '{.spec.containers[0].resources.limits.cpu}')" 500m
expect_mem "defaults-test got request memory 64Mi" "$(jp $NS pod/defaults-test '{.spec.containers[0].resources.requests.memory}')" 64Mi
check_not "too-big does not exist"          exists $NS pod/too-big
expect_match "rejected.txt has the LimitRange error" "$(file_text "$QDATA/rejected.txt")" 'maximum cpu usage per Container is 1'
summary
