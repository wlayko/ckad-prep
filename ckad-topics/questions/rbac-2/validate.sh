#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rbac-2
jane() { kubectl auth can-i "$@" -n $NS --as=jane 2>/dev/null; }
bob()  { kubectl auth can-i "$@" -n $NS --as=bob --as-group=release-team 2>/dev/null; }
section "Objects"
check  "Role release-manager exists"                        exists $NS role/release-manager
expect "RoleBinding → Role/release-manager"                 "$(jp $NS rolebinding/release-manager-binding '{.roleRef.kind}/{.roleRef.name}')" "Role/release-manager"
expect_has "binding has subject User jane"                  "$(jp $NS rolebinding/release-manager-binding '{.subjects[?(@.kind=="User")].name}')" "jane"
expect_has "binding has subject Group release-team"         "$(jp $NS rolebinding/release-manager-binding '{.subjects[?(@.kind=="Group")].name}')" "release-team"
section "User jane"
expect "jane can create deployments"                        "$(jane create deployments.apps)" "yes"
expect "jane can patch deployments"                         "$(jane patch deployments.apps)" "yes"
expect "jane can NOT delete deployments"                    "$(jane delete deployments.apps)" "no"
expect "jane can update deployments/scale"                  "$(jane update deployments.apps --subresource=scale)" "yes"
expect "jane can get pods/log"                              "$(jane get pods --subresource=log)" "yes"
expect "jane can NOT get pods (only their logs)"            "$(jane get pods)" "no"
expect "jane can get configmap release-config"              "$(jane get configmaps/release-config)" "yes"
expect "jane can NOT get configmap other-config"            "$(jane get configmaps/other-config)" "no"
expect "jane can NOT list configmaps"                       "$(jane list configmaps)" "no"
expect "jane can NOT create deployments in default"         "$(kubectl auth can-i create deployments.apps -n default --as=jane 2>/dev/null)" "no"
section "Group release-team"
expect "member of release-team can create deployments"      "$(bob create deployments.apps)" "yes"
expect "member of release-team can get pods/log"            "$(bob get pods --subresource=log)" "yes"
summary
