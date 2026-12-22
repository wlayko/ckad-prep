#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secret-5
TOKEN=tok-91be22f0c4d7
section "Decoded token"
expect "token.txt contains the decoded api-token"   "$(file_text "$QDATA/token.txt")" "$TOKEN"
section "Manifest with stringData"
check  "secret-v2.yaml exists"                      test -f "$QDATA/secret-v2.yaml"
check  "secret-v2.yaml uses stringData"             grep -q 'stringData:' "$QDATA/secret-v2.yaml"
check  "secret-v2.yaml is a valid manifest"         kubectl apply --dry-run=server -f "$QDATA/secret-v2.yaml"
check  "Secret app-secret-v2 exists"                exists $NS secret/app-secret-v2
expect "app-secret-v2 api-token"                    "$(secret_val $NS app-secret-v2 api-token)" "$TOKEN"
expect "app-secret-v2 environment"                  "$(secret_val $NS app-secret-v2 environment)" "staging"
section "Pod"
check  "Pod token-checker Ready"                    pod_ready $NS token-checker
expect "TOKEN inside the pod"                       "$(kexec $NS token-checker printenv TOKEN)" "$TOKEN"
expect "ENVIRONMENT inside the pod"                 "$(kexec $NS token-checker printenv ENVIRONMENT)" "staging"
summary
