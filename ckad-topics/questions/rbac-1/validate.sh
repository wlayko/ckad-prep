#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rbac-1; SA=system:serviceaccount:rbac-1:pod-watcher
can() { kubectl auth can-i "$@" --as=$SA 2>/dev/null; }
section "Objects"
check  "ServiceAccount pod-watcher exists"           exists $NS sa/pod-watcher
check  "Role pod-reader exists"                      exists $NS role/pod-reader
expect "RoleBinding → roleRef Role/pod-reader"       "$(jp $NS rolebinding/pod-watcher-binding '{.roleRef.kind}/{.roleRef.name}')" "Role/pod-reader"
expect "RoleBinding subject is SA rbac-1/pod-watcher" "$(jp $NS rolebinding/pod-watcher-binding '{.subjects[?(@.kind=="ServiceAccount")].namespace}/{.subjects[?(@.kind=="ServiceAccount")].name}')" "rbac-1/pod-watcher"
section "Permissions (kubectl auth can-i)"
expect "can get pods in rbac-1"            "$(can get pods -n $NS)" "yes"
expect "can list pods in rbac-1"           "$(can list pods -n $NS)" "yes"
expect "can watch pods in rbac-1"          "$(can watch pods -n $NS)" "yes"
expect "can NOT delete pods in rbac-1"     "$(can delete pods -n $NS)" "no"
expect "can NOT list pods in default"      "$(can list pods -n default)" "no"
expect "can NOT list secrets in rbac-1"    "$(can list secrets -n $NS)" "no"
section "Deployment"
expect "Deployment monitor uses SA pod-watcher" "$(jp $NS deploy/monitor '{.spec.template.spec.serviceAccountName}')" "pod-watcher"
check  "Deployment monitor rolled out"          deploy_ready $NS monitor
expect "can-list.txt contains 'yes'"            "$(file_text "$QDATA/can-list.txt")" "yes"
summary
