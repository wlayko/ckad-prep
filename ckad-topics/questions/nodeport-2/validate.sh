#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=nodeport-2; S=svc/reports-svc
expect "type NodePort"                    "$(jp $NS $S '{.spec.type}')" "NodePort"
expect "port 80 → targetPort 8080"        "$(jp $NS $S '{.spec.ports[0].port}->{.spec.ports[0].targetPort}')" "80->8080"
expect "nodePort 31000"                   "$(jp $NS $S '{.spec.ports[0].nodePort}')" "31000"
expect_match "curl <node-ip>:31000"       "$(curl -s -m 5 "http://$(node_ip):31000")" 'monthly report ready'
expect_match "out.txt has the page"       "$(file_text "$QDATA/out.txt")" 'monthly report ready'
summary
