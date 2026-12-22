#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
NS=secret-3
section "Secret"
check  "Secret app-files exists"                          exists $NS secret/app-files
expect "key credentials.json = content of credentials.json" "$(secret_val $NS app-files credentials.json)" "$(cat "$QDATA/credentials.json" 2>/dev/null)"
expect "key ca.crt = content of ca.pem"                   "$(secret_val $NS app-files ca.crt)" "$(cat "$QDATA/ca.pem" 2>/dev/null)"
section "Pod"
check  "Pod file-consumer is Ready"                       pod_ready $NS file-consumer
VOL=$(jp $NS pod/file-consumer '{.spec.volumes[?(@.secret.secretName=="app-files")].name}')
expect "a volume uses secret app-files"                   "$([ -n "$VOL" ] && echo yes)" "yes"
expect "volume defaultMode is 0400 (256 decimal)"         "$(jp $NS pod/file-consumer '{.spec.volumes[?(@.secret.secretName=="app-files")].secret.defaultMode}')" "256"
expect "item credentials.json → path creds/app.json"      "$(jp $NS pod/file-consumer '{.spec.volumes[?(@.secret.secretName=="app-files")].secret.items[?(@.key=="credentials.json")].path}')" "creds/app.json"
expect "mounted at /etc/app/secrets"                      "$(jp $NS pod/file-consumer "{.spec.containers[0].volumeMounts[?(@.name==\"$VOL\")].mountPath}")" "/etc/app/secrets"
expect "mount is readOnly"                                "$(jp $NS pod/file-consumer "{.spec.containers[0].volumeMounts[?(@.name==\"$VOL\")].readOnly}")" "true"
expect "/etc/app/secrets/creds/app.json content"          "$(kexec $NS file-consumer cat /etc/app/secrets/creds/app.json)" "$(cat "$QDATA/credentials.json" 2>/dev/null)"
check  "/etc/app/secrets/ca.crt exists"                   kexec $NS file-consumer test -f /etc/app/secrets/ca.crt
expect "file mode of app.json is 400"                     "$(kexec $NS file-consumer stat -L -c %a /etc/app/secrets/creds/app.json)" "400"
summary
