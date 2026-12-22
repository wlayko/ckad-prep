#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=init-1; P=pod/web-init
section "Pod"
expect "initContainer named prepare"              "$(jp $NS $P '{.spec.initContainers[*].name}')" "prepare"
expect "prepare mounts www at /work"              "$(jp $NS $P '{.spec.initContainers[0].volumeMounts[?(@.name=="www")].mountPath}')" "/work"
expect "web mounts www at /usr/share/nginx/html"  "$(jp $NS $P '{.spec.containers[?(@.name=="web")].volumeMounts[?(@.name=="www")].mountPath}')" "/usr/share/nginx/html"
expect_match "www is an emptyDir"                 "$(jp $NS $P '{.spec.volumes[?(@.name=="www")].emptyDir}')" '^\{.*\}$'
expect "initContainer terminated with exit code 0" "$(jp $NS $P '{.status.initContainerStatuses[0].state.terminated.exitCode}')" "0"
check  "Pod is Ready"                             pod_ready $NS web-init
section "Service + test"
expect_ge "web-init-svc has an endpoint"          "$(ready_endpoints $NS web-init-svc)" 1
expect_match "http://web-init-svc serves the page" "$(http_probe $NS http://web-init-svc)" 'Prepared by init'
expect_match "output.html saved"                  "$(file_text "$QDATA/output.html")" '<h1>Prepared by init</h1>'
summary
