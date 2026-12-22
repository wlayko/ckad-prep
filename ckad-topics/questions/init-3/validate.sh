#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=init-3; T='{.spec.template.spec'
expect "initContainers in order: init-base, init-extra" "$(jp $NS deploy/config-app "$T.initContainers[*].name}")" "init-base init-extra"
expect "init-base mounts config at /config"   "$(jp $NS deploy/config-app "$T.initContainers[?(@.name==\"init-base\")].volumeMounts[?(@.name==\"config\")].mountPath}")" "/config"
expect "init-extra mounts config at /config"  "$(jp $NS deploy/config-app "$T.initContainers[?(@.name==\"init-extra\")].volumeMounts[?(@.name==\"config\")].mountPath}")" "/config"
check  "Deployment rolled out (2/2)"          deploy_ready $NS config-app
P=$(pod_of $NS app=config-app)
expect "main container log = env=prod / feature=on" "$(kubectl -n $NS logs "$P" -c app 2>/dev/null | tr '\n' '|' )" "env=prod|feature=on|"
summary
