#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=netpol-2; P=netpol/frontend-egress
RULES=$(jp $NS $P '{range .spec.egress[*]}{.to[*].podSelector.matchLabels.app}|{.ports[*].port}{"\n"}{end}')
section "Spec"
check  "NetworkPolicy frontend-egress exists"        exists $NS $P
expect "podSelector app=frontend (source pods)"      "$(jp $NS $P '{.spec.podSelector.matchLabels.app}')" "frontend"
expect_has "policyTypes contains Egress"             "$(jp $NS $P '{.spec.policyTypes[*]}')" "Egress"
rule_where() { echo "$RULES" | awk -F'|' "$1" | head -1; }
expect_match "a rule allows app=backend on 8080"     "$(rule_where '$1 ~ /backend/ && $2 ~ /(^| )8080( |$)/')" '8080'
expect_match "a SEPARATE rule allows port 53"        "$(rule_where '$1 !~ /backend/ && $2 ~ /(^| )53( |$)/')" '53'
expect "backend and DNS are NOT in the same rule (that would AND them)" "$(rule_where '$1 ~ /backend/ && $2 ~ /(^| )53( |$)/')" ""
expect_has "DNS allowed over UDP"                    "$(jp $NS $P '{.spec.egress[*].ports[?(@.port==53)].protocol}')" "UDP"
expect_has "DNS allowed over TCP"                    "$(jp $NS $P '{.spec.egress[*].ports[?(@.port==53)].protocol}')" "TCP"
section "Connectivity"
check  "frontend → http://backend-svc:8080 (needs DNS + backend rule)" can_reach $NS frontend http://backend-svc:8080
if netpol_enforced; then
  check_not "frontend → cache-svc:6379 is blocked"   can_reach $NS frontend http://cache-svc:6379
else
  skip "deny check (this cluster's CNI does not enforce NetworkPolicy)"
fi
summary
