#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

create_namespace
k run writer --image=busybox:1.36 --restart=Never --command -- sh -c 'echo writer-online; sleep 86400'
k wait --for=condition=Ready pod/writer --timeout=120s
k run broken --image=registry.k8s.io/kubectl:v1.32.0 --restart=OnFailure -- \
  get --raw "/api/v1/namespaces/$NS/pods/writer/log"
