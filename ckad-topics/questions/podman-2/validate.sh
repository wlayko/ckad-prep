#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
E=$(cengine); CF="$QDATA/src/Containerfile.prod"; TAR="$QDATA/ckad-api-2.0.1.tar"
insp() { $E image inspect ckad-api:2.0.1 --format "$1" 2>/dev/null; }
section "Containerfile"
check  "Containerfile.prod exists"                         test -f "$CF"
check  "FROM docker.io/library/alpine:3.20"                grep -Eiq '^FROM +docker\.io/library/alpine:3\.20' "$CF"
section "Image"
check  "image ckad-api:2.0.1 exists"                       $E image inspect ckad-api:2.0.1
check  "image ckad-api:latest exists"                      $E image inspect ckad-api:latest
expect "both tags point to the same image"                 "$($E image inspect ckad-api:latest --format '{{.Id}}' 2>/dev/null)" "$(insp '{{.Id}}')"
expect "label maintainer"                                  "$(insp '{{index .Config.Labels "maintainer"}}')" "ckad@example.com"
expect_match "env APP_ENV=production"                      "$(insp '{{json .Config.Env}}')" 'APP_ENV=production'
expect "user 1001"                                         "$(insp '{{.Config.User}}')" "1001"
expect_match "entrypoint /usr/local/bin/app.sh"            "$(insp '{{json .Config.Entrypoint}}')" '/usr/local/bin/app.sh'
expect_match "container runs and prints uid 1001 / production" "$($E run --rm ckad-api:2.0.1 2>/dev/null)" 'uid 1001 in production'
section "OCI archive"
check  "tarball exists"                                    test -s "$TAR"
check  "tarball is an OCI layout (oci-layout + index.json)" sh -c "tar -tf '$TAR' | grep -Eq '(^|/)oci-layout$' && tar -tf '$TAR' | grep -Eq '(^|/)index.json$'"
summary
