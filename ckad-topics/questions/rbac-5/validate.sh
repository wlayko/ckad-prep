#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=rbac-5; SA=system:serviceaccount:rbac-5:metrics-agent
can() { kubectl auth can-i "$@" -n $NS --as=$SA 2>/dev/null; }
expect "RoleBinding metrics-agent-binding → Role/role-b (least privilege)" "$(jp $NS rolebinding/metrics-agent-binding '{.roleRef.kind}/{.roleRef.name}')" "Role/role-b"
expect "binding subject = SA rbac-5/metrics-agent" "$(jp $NS rolebinding/metrics-agent-binding '{.subjects[0].kind}/{.subjects[0].namespace}/{.subjects[0].name}')" "ServiceAccount/rbac-5/metrics-agent"
expect "no other bindings to role-c exist"        "$(kubectl -n $NS get rolebindings -o jsonpath='{.items[?(@.roleRef.name=="role-c")].metadata.name}' 2>/dev/null)" ""
expect "role-c was not modified (still wildcard)" "$(jp $NS role/role-c '{.rules[0].verbs[0]}')" "*"
expect "SA can list pods"                         "$(can list pods)" "yes"
expect "SA can list services"                     "$(can list services)" "yes"
expect "SA can NOT delete pods"                   "$(can delete pods)" "no"
expect "SA can NOT read secrets"                  "$(can get secrets)" "no"
expect "Deployment uses SA metrics-agent"         "$(jp $NS deploy/metrics-agent '{.spec.template.spec.serviceAccountName}')" "metrics-agent"
check  "Deployment rolled out"                    deploy_ready $NS metrics-agent
sleep 6
expect_match "logs show HTTP 200 for pods AND services" "$(kubectl -n $NS logs deploy/metrics-agent --tail=1 2>/dev/null)" 'pods -> HTTP 200 \| services -> HTTP 200'
summary
