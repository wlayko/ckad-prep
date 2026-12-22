#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rbac-3; SA=system:serviceaccount:rbac-3:log-shipper
can() { kubectl auth can-i "$@" -n $NS --as=$SA 2>/dev/null; }
section "Permissions"
expect "SA can list pods"              "$(can list pods)" "yes"
expect "SA can get pods"               "$(can get pods)" "yes"
expect "SA can get pods/log"           "$(can get pods --subresource=log)" "yes"
expect "SA can NOT delete pods"        "$(can delete pods)" "no"
expect "SA can NOT watch pods"         "$(can watch pods)" "no"
expect "SA can NOT list secrets"       "$(can list secrets)" "no"
section "Objects kept"
check  "Role log-reader still exists"              exists $NS role/log-reader
check  "RoleBinding log-reader-binding exists"     exists $NS rolebinding/log-reader-binding
expect "binding subject = SA rbac-3/log-shipper"   "$(jp $NS rolebinding/log-reader-binding '{.subjects[0].kind}/{.subjects[0].namespace}/{.subjects[0].name}')" "ServiceAccount/rbac-3/log-shipper"
section "Workload"
sleep 6
expect_match "latest log line shows HTTP 200"      "$(kubectl -n $NS logs deploy/log-shipper --tail=1 2>/dev/null)" 'HTTP 200'
summary
