#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=init-4; P=pod/app-with-sidecar
expect "log-shipper is an initContainer"           "$(jp $NS $P '{.spec.initContainers[*].name}')" "log-shipper"
expect "log-shipper restartPolicy Always (native sidecar)" "$(jp $NS $P '{.spec.initContainers[?(@.name=="log-shipper")].restartPolicy}')" "Always"
expect "app is the regular container"              "$(jp $NS $P '{.spec.containers[*].name}')" "app"
expect "log-shipper mounts logs at /logs"          "$(jp $NS $P '{.spec.initContainers[0].volumeMounts[?(@.name=="logs")].mountPath}')" "/logs"
expect "app mounts logs at /logs"                  "$(jp $NS $P '{.spec.containers[0].volumeMounts[?(@.name=="logs")].mountPath}')" "/logs"
check  "Pod is Ready"                              pod_ready $NS app-with-sidecar
expect "log-shipper is running (started)"          "$(jp $NS $P '{.status.initContainerStatuses[0].started}')" "true"
sleep 4
expect_match "log-shipper logs show app lines"     "$(kubectl -n $NS logs app-with-sidecar -c log-shipper --tail=5 2>/dev/null)" 'order processed'
summary
