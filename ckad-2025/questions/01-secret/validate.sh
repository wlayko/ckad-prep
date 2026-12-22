#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "Secret holds both original values" spec secret/app-secret '
  .type == "Opaque" and (.data.USERNAME | @base64d) == "admin" and (.data.PASSWORD | @base64d) == "admin123"'
check "app loads both keys from app-secret without overrides" spec pod/web '
  any(.spec.containers[]; .name == "app" and .image == "nginx:1.27-alpine"
    and any(.envFrom[]?; .secretRef.name == "app-secret" and (.prefix // "") == "")
    and all(.env[]?; .name != "USERNAME" and .name != "PASSWORD"))'
check "Pod is Ready" k wait --for=condition=Ready pod/web --timeout=60s
check "Original environment is available inside app" k exec web -c app -- sh -c \
  '[ "$USERNAME" = admin ] && [ "$PASSWORD" = admin123 ]'
score
