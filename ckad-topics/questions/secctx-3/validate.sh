#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secctx-3; D=deploy/billing; F="$QDATA/billing.yaml"
P='{.spec.template.spec.securityContext'
C='{.spec.template.spec.containers[?(@.name=="billing")].securityContext'
section "Manifest"
expect "billing.yaml has exactly 2 securityContext keys" "$(grep -c 'securityContext:' "$F" 2>/dev/null)" "2"
check  "billing.yaml applies cleanly (server dry-run)"   kubectl apply --dry-run=server -f "$F"
section "Live object"
expect "pod runAsUser 1001"                  "$(jp $NS $D "$P.runAsUser}")" "1001"
expect "pod runAsGroup 1001"                 "$(jp $NS $D "$P.runAsGroup}")" "1001"
expect "pod runAsNonRoot true"               "$(jp $NS $D "$P.runAsNonRoot}")" "true"
expect "pod seccompProfile RuntimeDefault"   "$(jp $NS $D "$P.seccompProfile.type}")" "RuntimeDefault"
expect "container allowPrivilegeEscalation false" "$(jp $NS $D "$C.allowPrivilegeEscalation}")" "false"
expect "container privileged false"          "$(jp $NS $D "$C.privileged}")" "false"
expect "container drops ALL capabilities"    "$(jp $NS $D "$C.capabilities.drop[*]}")" "ALL"
check  "all replicas available"              deploy_ready $NS billing
expect "process runs as uid 1001"            "$(kexec $NS "$(pod_of $NS app=billing)" id -u)" "1001"
summary
