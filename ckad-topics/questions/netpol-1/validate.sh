#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=netpol-1
section "default-deny-ingress"
check  "exists"                                 exists $NS netpol/default-deny-ingress
expect "podSelector is empty (all pods)"        "$(jp $NS netpol/default-deny-ingress '{.spec.podSelector.matchLabels}{.spec.podSelector.matchExpressions}')" ""
expect_has "policyTypes contains Ingress"       "$(jp $NS netpol/default-deny-ingress '{.spec.policyTypes[*]}')" "Ingress"
expect_no_match "does not restrict Egress"      "$(jp $NS netpol/default-deny-ingress '{.spec.policyTypes[*]}')" 'Egress'
expect_match "has no ingress rules"             "$(jp $NS netpol/default-deny-ingress '{.spec.ingress}')" '^(\[\])?$'
section "allow-api-to-db"
expect "podSelector app=db"                     "$(jp $NS netpol/allow-api-to-db '{.spec.podSelector.matchLabels.app}')" "db"
expect "from podSelector app=api"               "$(jp $NS netpol/allow-api-to-db '{.spec.ingress[*].from[*].podSelector.matchLabels.app}')" "api"
expect "port 5432"                              "$(jp $NS netpol/allow-api-to-db '{.spec.ingress[*].ports[*].port}')" "5432"
expect_match "protocol TCP (or default)"        "$(jp $NS netpol/allow-api-to-db '{.spec.ingress[*].ports[*].protocol}')" '^(TCP)?$'
section "Connectivity"
check  "api → db-svc:5432 works"                can_reach $NS api http://db-svc:5432
if netpol_enforced; then
  check_not "web → db-svc:5432 is blocked"      can_reach $NS web http://db-svc:5432
else
  skip "deny checks (this cluster's CNI does not enforce NetworkPolicy)"
fi
summary
