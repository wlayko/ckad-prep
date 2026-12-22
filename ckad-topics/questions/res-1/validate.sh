#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=res-1
r() { jp $NS "pod/$1" "{.spec.containers[?(@.name==\"$2\")].resources.$3}"; }
section "web-with-proxy / web"
expect_cpu "web requests.cpu 100m"        "$(r web-with-proxy web requests.cpu)" 100m
expect_mem "web requests.memory 128Mi"    "$(r web-with-proxy web requests.memory)" 128Mi
expect_cpu "web limits.cpu 250m"          "$(r web-with-proxy web limits.cpu)" 250m
expect_mem "web limits.memory 256Mi"      "$(r web-with-proxy web limits.memory)" 256Mi
section "web-with-proxy / proxy"
expect_cpu "proxy requests.cpu 50m"       "$(r web-with-proxy proxy requests.cpu)" 50m
expect_mem "proxy requests.memory 32Mi"   "$(r web-with-proxy proxy requests.memory)" 32Mi
expect_cpu "proxy limits.cpu 100m"        "$(r web-with-proxy proxy limits.cpu)" 100m
expect_mem "proxy limits.memory 64Mi"     "$(r web-with-proxy proxy limits.memory)" 64Mi
check  "web-with-proxy Ready"             pod_ready $NS web-with-proxy
expect "web-with-proxy QoS Burstable"     "$(jp $NS pod/web-with-proxy '{.status.qosClass}')" "Burstable"
section "critical"
expect "critical QoS Guaranteed"          "$(jp $NS pod/critical '{.status.qosClass}')" "Guaranteed"
expect_cpu "critical cpu 200m"            "$(jp $NS pod/critical '{.spec.containers[0].resources.limits.cpu}')" 200m
expect_mem "critical memory 128Mi"        "$(jp $NS pod/critical '{.spec.containers[0].resources.limits.memory}')" 128Mi
check  "critical Ready"                   pod_ready $NS critical
summary
