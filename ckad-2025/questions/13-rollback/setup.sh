#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
k create deployment web --image=nginx:1.22 --replicas=2
k rollout status deploy/web --timeout=120s
