#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secctx-1; P=pod/secure-app
section "Spec"
expect "pod-level runAsUser 1000"                 "$(jp $NS $P '{.spec.securityContext.runAsUser}')" "1000"
expect "pod-level runAsGroup 3000"                "$(jp $NS $P '{.spec.securityContext.runAsGroup}')" "3000"
expect "pod-level fsGroup 2000"                   "$(jp $NS $P '{.spec.securityContext.fsGroup}')" "2000"
expect "container allowPrivilegeEscalation false" "$(jp $NS $P '{.spec.containers[0].securityContext.allowPrivilegeEscalation}')" "false"
expect_match "volume 'data' is an emptyDir"      "$(jp $NS $P '{.spec.volumes[?(@.name=="data")].emptyDir}')" '^\{.*\}$'
expect "volume 'data' mounted at /data"           "$(jp $NS $P '{.spec.containers[0].volumeMounts[?(@.name=="data")].mountPath}')" "/data"
section "Runtime"
check  "Pod is Ready"                             pod_ready $NS secure-app
expect "id -u = 1000"                             "$(kexec $NS secure-app id -u)" "1000"
expect "id -g = 3000"                             "$(kexec $NS secure-app id -g)" "3000"
expect_has "supplementary groups include 2000"    "$(kexec $NS secure-app id -G)" "2000"
expect "/data is owned by group 2000 (fsGroup)"   "$(kexec $NS secure-app stat -c %g /data)" "2000"
check  "user can write to /data"                  kexec $NS secure-app touch /data/ok
summary
