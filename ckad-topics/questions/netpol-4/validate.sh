#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=netpol-4; P=netpol/allow-prometheus
URL=http://metrics-svc.netpol-4.svc.cluster.local:9090
FROM=$(jp $NS $P '{range .spec.ingress[*].from[*]}{.namespaceSelector.matchLabels.team}|{.podSelector.matchLabels.app}{"\n"}{end}')
section "Spec"
check  "NetworkPolicy allow-prometheus exists"    exists $NS $P
expect "podSelector app=metrics-api"              "$(jp $NS $P '{.spec.podSelector.matchLabels.app}')" "metrics-api"
expect_has "policyTypes contains Ingress"         "$(jp $NS $P '{.spec.policyTypes[*]}')" "Ingress"
expect "one 'from' entry with namespaceSelector team=monitoring AND podSelector app=prometheus" "$FROM" "monitoring|prometheus"
expect "only port 9090"                           "$(jp $NS $P '{.spec.ingress[*].ports[*].port}')" "9090"
section "Connectivity"
check  "netpol-4-mon/prometheus → metrics-svc works" can_reach netpol-4-mon prometheus $URL
if netpol_enforced; then
  check_not "netpol-4-mon/grafana is blocked"        can_reach netpol-4-mon grafana $URL
  check_not "netpol-4-other/prometheus is blocked"   can_reach netpol-4-other prometheus $URL
else
  skip "deny checks (this cluster's CNI does not enforce NetworkPolicy)"
fi
summary
