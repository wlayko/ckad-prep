#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
SA=system:serviceaccount:rbac-4:auditor
can() { kubectl auth can-i "$@" --as=$SA 2>/dev/null; }
section "Cluster-wide"
check  "ClusterRole node-namespace-reader exists"    cexists clusterrole/node-namespace-reader
expect "ClusterRoleBinding → ClusterRole/node-namespace-reader" "$(jpc clusterrolebinding/auditor-node-ns-reader '{.roleRef.kind}/{.roleRef.name}')" "ClusterRole/node-namespace-reader"
expect "can list nodes"                 "$(can list nodes)" "yes"
expect "can watch namespaces"           "$(can watch namespaces)" "yes"
expect "can NOT delete nodes"           "$(can delete nodes)" "no"
expect "can NOT create namespaces"      "$(can create namespaces)" "no"
section "Namespace-scoped view"
expect "RoleBinding auditor-view (in rbac-4-apps) → ClusterRole/view" "$(jp rbac-4-apps rolebinding/auditor-view '{.roleRef.kind}/{.roleRef.name}')" "ClusterRole/view"
expect "can list pods in rbac-4-apps"           "$(can list pods -n rbac-4-apps)" "yes"
expect "can list deployments in rbac-4-apps"    "$(can list deployments.apps -n rbac-4-apps)" "yes"
expect "can NOT delete pods in rbac-4-apps"     "$(can delete pods -n rbac-4-apps)" "no"
expect "can NOT read secrets in rbac-4-apps (view excludes secrets)" "$(can get secrets -n rbac-4-apps)" "no"
expect "can NOT list pods in rbac-4"            "$(can list pods -n rbac-4)" "no"
expect "can NOT list pods in default"           "$(can list pods -n default)" "no"
summary
