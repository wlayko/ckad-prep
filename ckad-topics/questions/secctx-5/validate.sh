#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secctx-5; D=deploy/reporter
T='{.spec.template.spec'
expect "runAsNonRoot still true (pod or container)"  "$(jp $NS $D "$T.securityContext.runAsNonRoot}$T.containers[0].securityContext.runAsNonRoot}" | grep -o true | head -1)" "true"
expect "readOnlyRootFilesystem still true"           "$(jp $NS $D "$T.containers[0].securityContext.readOnlyRootFilesystem}")" "true"
expect "runs as user 1000 (pod or container)"        "$(jp $NS $D "$T.containers[0].securityContext.runAsUser}{\" \"}$T.securityContext.runAsUser}" | awk '{print $1}')" "1000"
expect_match "emptyDir volume 'tmp'"                 "$(jp $NS $D "$T.volumes[?(@.name==\"tmp\")].emptyDir}")" '^\{.*\}$'
expect "volume 'tmp' mounted at /tmp"                "$(jp $NS $D "$T.containers[0].volumeMounts[?(@.name==\"tmp\")].mountPath}")" "/tmp"
check  "all replicas available"                      deploy_ready $NS reporter
P=$(pod_of $NS app=reporter)
expect "process uid is 1000"                         "$(kexec $NS "$P" id -u)" "1000"
check  "/tmp/report.txt was written"                 kexec $NS "$P" test -s /tmp/report.txt
summary
