#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
k create deployment backend --image=nginx:1.27-alpine --replicas=2
k expose deployment backend --name=backend-svc --port=8080 --target-port=80 --selector=app=backned
k rollout status deployment/backend --timeout=120s
