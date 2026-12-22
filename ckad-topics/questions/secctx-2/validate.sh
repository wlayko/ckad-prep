#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secctx-2; P=pod/net-tools; S='{.spec.containers[?(@.name=="tools")].securityContext'
section "Spec"
expect_set "capabilities.drop = ALL"          "$(jp $NS $P "$S.capabilities.drop[*]}")" "ALL"
expect_set "capabilities.add = NET_ADMIN SYS_TIME" "$(jp $NS $P "$S.capabilities.add[*]}" | sed 's/CAP_//g')" "NET_ADMIN SYS_TIME"
expect "readOnlyRootFilesystem true"          "$(jp $NS $P "$S.readOnlyRootFilesystem}")" "true"
expect_match "privileged false (or unset)"    "$(jp $NS $P "$S.privileged}")" '^(false)?$'
TMPVOL=$(jp $NS $P '{.spec.containers[0].volumeMounts[?(@.mountPath=="/tmp")].name}')
expect_match "an emptyDir volume is mounted at /tmp" "$([ -n "$TMPVOL" ] && jp $NS $P "{.spec.volumes[?(@.name==\"$TMPVOL\")].emptyDir}")" '^\{.*\}$'
section "Runtime"
check  "Pod is Ready"                         pod_ready $NS net-tools
check_not "writing to / fails (read-only)"    kexec $NS net-tools touch /should-fail
check  "writing to /tmp works"                kexec $NS net-tools touch /tmp/ok
expect_match "effective caps = NET_ADMIN + SYS_TIME only (CapEff 0x2001000)" "$(kexec $NS net-tools grep CapEff /proc/1/status)" '0000000002001000'
summary
