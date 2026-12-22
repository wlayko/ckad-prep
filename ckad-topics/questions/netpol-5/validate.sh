#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=netpol-5
section "default-deny-egress"
expect "podSelector empty"                     "$(jp $NS netpol/default-deny-egress '{.spec.podSelector.matchLabels}{.spec.podSelector.matchExpressions}')" ""
expect_has "policyTypes contains Egress"       "$(jp $NS netpol/default-deny-egress '{.spec.policyTypes[*]}')" "Egress"
expect_set "only port 53 allowed (UDP+TCP)"    "$(jp $NS netpol/default-deny-egress '{.spec.egress[*].ports[*].protocol}')" "UDP TCP"
expect "allowed ports are all 53"              "$(jp $NS netpol/default-deny-egress '{.spec.egress[*].ports[*].port}' | tr ' ' '\n' | sort -u)" "53"
section "fetcher-external"
F=netpol/fetcher-external
expect "podSelector app=fetcher"               "$(jp $NS $F '{.spec.podSelector.matchLabels.app}')" "fetcher"
expect "ipBlock cidr 0.0.0.0/0"                "$(jp $NS $F '{.spec.egress[*].to[*].ipBlock.cidr}')" "0.0.0.0/0"
expect_set "except = the 3 private ranges"     "$(jp $NS $F '{.spec.egress[*].to[*].ipBlock.except[*]}')" "10.0.0.0/8 172.16.0.0/12 192.168.0.0/16"
expect_match "ports 80 + 443 in the SAME rule as the ipBlock" "$(jp $NS $F '{range .spec.egress[*]}{.to[*].ipBlock.cidr}|{.ports[*].port}{"\n"}{end}')" '0\.0\.0\.0/0\|(80 443|443 80)'
section "worker ⇄ fetcher"
expect "worker-to-fetcher: podSelector app=worker"     "$(jp $NS netpol/worker-to-fetcher '{.spec.podSelector.matchLabels.app}')" "worker"
expect_has "worker-to-fetcher: policyTypes Egress"     "$(jp $NS netpol/worker-to-fetcher '{.spec.policyTypes[*]}')" "Egress"
expect "worker-to-fetcher: to app=fetcher :8080"       "$(jp $NS netpol/worker-to-fetcher '{.spec.egress[*].to[*].podSelector.matchLabels.app}:{.spec.egress[*].ports[*].port}')" "fetcher:8080"
expect "fetcher-from-worker: podSelector app=fetcher"  "$(jp $NS netpol/fetcher-from-worker '{.spec.podSelector.matchLabels.app}')" "fetcher"
expect_has "fetcher-from-worker: policyTypes Ingress"  "$(jp $NS netpol/fetcher-from-worker '{.spec.policyTypes[*]}')" "Ingress"
expect "fetcher-from-worker: from app=worker :8080"    "$(jp $NS netpol/fetcher-from-worker '{.spec.ingress[*].from[*].podSelector.matchLabels.app}:{.spec.ingress[*].ports[*].port}')" "worker:8080"
section "Connectivity"
check  "worker → http://fetcher-svc:8080 works"        can_reach $NS worker http://fetcher-svc:8080
if netpol_enforced; then
  check_not "intruder → fetcher-svc is blocked"        can_reach $NS intruder http://fetcher-svc:8080
else
  skip "deny check (this cluster's CNI does not enforce NetworkPolicy)"
fi
summary
