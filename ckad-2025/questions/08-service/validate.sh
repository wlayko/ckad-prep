#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "Service selects app=backend on port 8080" spec svc/backend-svc '
  .spec.selector == {"app":"backend"} and any(.spec.ports[]; .protocol == "TCP" and .port == 8080)'
check "Deployment has two Ready replicas" spec deploy/backend '.spec.replicas == 2 and .status.readyReplicas == 2'
check "Both Pods are Ready endpoints on backend port 80" service_endpoints backend-svc 80 2
score
