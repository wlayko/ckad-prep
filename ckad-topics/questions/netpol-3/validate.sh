#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=netpol-3
section "Nothing else changed"
expect "NetworkPolicies unchanged"            "$(kubectl -n $NS get netpol -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.resourceVersion} {end}' 2>/dev/null)" "$(cat "$QDATA/.netpol-rv" 2>/dev/null)"
expect "web/storage/db labels unchanged"      "$(jp $NS pod/web '{.metadata.labels.app}')/$(jp $NS pod/storage '{.metadata.labels.app}')/$(jp $NS pod/db '{.metadata.labels.app}')" "web/storage/db"
section "newpod labels"
expect "role=client (egress allowed)"         "$(jp $NS pod/newpod '{.metadata.labels.role}')" "client"
expect "web-access=true"                      "$(jp $NS pod/newpod '{.metadata.labels.web-access}')" "true"
expect "storage-access=true"                  "$(jp $NS pod/newpod '{.metadata.labels.storage-access}')" "true"
expect "no db-access label (least privilege)" "$(jp $NS pod/newpod '{.metadata.labels.db-access}')" ""
section "Connectivity"
check  "newpod → web-svc works"               can_reach $NS newpod http://web-svc
check  "newpod → storage-svc works"           can_reach $NS newpod http://storage-svc
if netpol_enforced; then
  check_not "newpod → db-svc is blocked"      can_reach $NS newpod http://db-svc
else
  skip "deny check (this cluster's CNI does not enforce NetworkPolicy)"
fi
summary
