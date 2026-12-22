#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secret-6
section "TLS secret"
expect "shop-tls type kubernetes.io/tls"          "$(jp $NS secret/shop-tls '{.type}')" "kubernetes.io/tls"
expect "tls.crt matches /opt/ckad/secret-6/tls.crt" "$(secret_val $NS shop-tls tls.crt)" "$(cat "$QDATA/tls.crt" 2>/dev/null)"
expect "tls.key matches /opt/ckad/secret-6/tls.key" "$(secret_val $NS shop-tls tls.key | md5sum)" "$(md5sum < "$QDATA/tls.key" 2>/dev/null)"
section "docker-registry secret"
expect "private-reg type kubernetes.io/dockerconfigjson" "$(jp $NS secret/private-reg '{.type}')" "kubernetes.io/dockerconfigjson"
CFG=$(secret_val $NS private-reg .dockerconfigjson)
expect_match "registry server registry.ckad.local:5000"  "$CFG" 'registry\.ckad\.local:5000'
expect_match "username ci-bot"                           "$CFG" '"username": ?"ci-bot"'
expect_match "password r3g1stry-pw"                      "$CFG" '"password": ?"r3g1stry-pw"'
section "ServiceAccount + Pod"
expect_has "SA deployer has imagePullSecrets private-reg" "$(jp $NS sa/deployer '{.imagePullSecrets[*].name}')" "private-reg"
expect     "Pod shop uses SA deployer"                    "$(jp $NS pod/shop '{.spec.serviceAccountName}')" "deployer"
expect_has "Pod shop got imagePullSecrets private-reg"    "$(jp $NS pod/shop '{.spec.imagePullSecrets[*].name}')" "private-reg"
check      "Pod shop is Ready"                            pod_ready $NS shop
summary
