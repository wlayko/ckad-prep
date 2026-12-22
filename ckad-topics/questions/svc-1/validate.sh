#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=svc-1
expect "Deployment labels unchanged (app=orders,tier=backend)" "$(jp $NS deploy/orders '{.spec.template.metadata.labels.app},{.spec.template.metadata.labels.tier}')" "orders,backend"
expect "Deployment still has 3 replicas"      "$(jp $NS deploy/orders '{.spec.replicas}')" "3"
expect "orders-svc selector app=orders"       "$(jp $NS svc/orders-svc '{.spec.selector.app}')" "orders"
expect "orders-svc has 3 ready endpoints"     "$(ready_endpoints $NS orders-svc)" "3"
expect_match "http://orders-svc answers"      "$(http_probe $NS http://orders-svc)" 'Welcome to nginx'
summary
