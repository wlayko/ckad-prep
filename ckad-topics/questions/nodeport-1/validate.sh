#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=nodeport-1; S=svc/frontend-np
expect "type NodePort"                   "$(jp $NS $S '{.spec.type}')" "NodePort"
expect "port 8080"                       "$(jp $NS $S '{.spec.ports[0].port}')" "8080"
expect "targetPort 80"                   "$(jp $NS $S '{.spec.ports[0].targetPort}')" "80"
expect "nodePort 30080"                  "$(jp $NS $S '{.spec.ports[0].nodePort}')" "30080"
expect "selector app=frontend"           "$(jp $NS $S '{.spec.selector.app}')" "frontend"
expect "2 ready endpoints"               "$(ready_endpoints $NS frontend-np)" "2"
expect_match "curl http://<node-ip>:30080" "$(curl -s -m 5 "http://$(node_ip):30080")" 'Welcome to nginx'
expect_match "in-cluster http://frontend-np:8080" "$(http_probe $NS http://frontend-np:8080)" 'Welcome to nginx'
summary
