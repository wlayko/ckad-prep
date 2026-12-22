#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/lab.sh"

check "nginx probes /ready over HTTP on port 80 after 5s" spec deploy/web '
  any(.spec.template.spec.containers[]; . as $c | .name == "nginx" and
    (.readinessProbe | .initialDelaySeconds == 5 and .httpGet.path == "/ready"
      and (.httpGet.scheme // "HTTP") == "HTTP" and (.httpGet.host // "") == ""
      and (.httpGet.port as $port | $port == 80 or any($c.ports[]?; .name == $port and .containerPort == 80))))'
check "Updated Deployment is Ready" ready_deployment web
score
