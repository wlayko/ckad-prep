#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
E=$(cengine); TAR="$QDATA/ckad-web-1.0.tar"
check  "image ckad-web:1.0 exists locally ($E)"         $E image inspect ckad-web:1.0
check  "tarball $TAR exists"                            test -s "$TAR"
check  "tarball is docker-archive (has manifest.json)"  sh -c "tar -tf '$TAR' | grep -qx 'manifest.json'"
expect_match "tarball manifest contains tag ckad-web:1.0" "$(tar -xOf "$TAR" manifest.json 2>/dev/null)" 'ckad-web:1\.0'
expect_match "image CMD runs httpd on 8080"             "$($E image inspect ckad-web:1.0 --format '{{json .Config.Cmd}}' 2>/dev/null)" 'httpd.*8080'
summary
