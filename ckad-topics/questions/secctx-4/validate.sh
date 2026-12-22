#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secctx-4; P=pod/multi-sec
c() { jp $NS $P "{.spec.containers[?(@.name==\"$1\")].securityContext.$2}"; }
section "Spec"
expect "pod runAsUser 1000"                     "$(jp $NS $P '{.spec.securityContext.runAsUser}')" "1000"
expect "pod runAsNonRoot true"                  "$(jp $NS $P '{.spec.securityContext.runAsNonRoot}')" "true"
expect "pod seccompProfile RuntimeDefault"      "$(jp $NS $P '{.spec.securityContext.seccompProfile.type}')" "RuntimeDefault"
expect "app: no container-level runAsUser"      "$(c app runAsUser)" ""
expect "sidecar runAsUser 2000"                 "$(c sidecar runAsUser)" "2000"
expect "sidecar runAsGroup 2500"                "$(c sidecar runAsGroup)" "2500"
expect "app allowPrivilegeEscalation false"     "$(c app allowPrivilegeEscalation)" "false"
expect "sidecar allowPrivilegeEscalation false" "$(c sidecar allowPrivilegeEscalation)" "false"
section "Runtime"
check  "Pod is Ready (2/2)"                     pod_ready $NS multi-sec
expect "app runs as uid 1000"                   "$(kexec_c $NS multi-sec app id -u)" "1000"
expect "sidecar runs as uid 2000"               "$(kexec_c $NS multi-sec sidecar id -u)" "2000"
expect "sidecar runs as gid 2500"               "$(kexec_c $NS multi-sec sidecar id -g)" "2500"
summary
