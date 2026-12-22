#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "web.example.com routes / to app-svc:80" spec ingress/host-ing '
  any(.spec.rules[]; .host == "web.example.com" and any(.http.paths[];
    .path == "/" and .pathType == "Prefix" and .backend.service == {"name":"app-svc","port":{"number":80}}))'

check "Ready backend endpoint for app-svc" service_endpoints app-svc 80 1
score
