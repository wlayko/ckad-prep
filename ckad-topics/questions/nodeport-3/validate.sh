#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=nodeport-3; S=svc/echo-np
p() { jp $NS $S "{.spec.ports[?(@.name==\"$1\")].port}/{.spec.ports[?(@.name==\"$1\")].targetPort}/{.spec.ports[?(@.name==\"$1\")].nodePort}"; }
expect "type NodePort"                       "$(jp $NS $S '{.spec.type}')" "NodePort"
expect "http: 80 / 5678 / 32080"             "$(p http)" "80/5678/32080"
expect "admin: 81 / 5679 / 32081"            "$(p admin)" "81/5679/32081"
expect "1 ready endpoint"                    "$(ready_endpoints $NS echo-np)" "1"
IP=$(node_ip)
expect_match "curl <node-ip>:32080 → api"    "$(curl -s -m 5 "http://$IP:32080")" 'echo api'
expect_match "curl <node-ip>:32081 → admin"  "$(curl -s -m 5 "http://$IP:32081")" 'echo admin'
summary
