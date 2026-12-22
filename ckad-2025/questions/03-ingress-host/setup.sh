#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
k create deployment web --image=nginx:1.27-alpine
k expose deployment web --name=app-svc --port=80 --target-port=80

k create ingress host-ing --default-backend=app-svc:80
k rollout status deployment/web --timeout=120s
