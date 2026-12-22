#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
E=$(cengine)
check  "image mystery-tool:7.4 is loaded"                  $E image inspect mystery-tool:7.4
expect_match "image-name.txt = mystery-tool:7.4"           "$(file_text "$QDATA/image-name.txt")" '^(localhost/|docker\.io/library/)?mystery-tool:7\.4$'
expect "version.txt = 7.4.2"                               "$(file_text "$QDATA/version.txt")" "7.4.2"
check  "image mystery-tool:7.5 exists"                     $E image inspect mystery-tool:7.5
expect "mystery-tool:7.5 label version = 7.5.0 (RELEASE build arg)" "$($E image inspect mystery-tool:7.5 --format '{{index .Config.Labels "org.opencontainers.image.version"}}' 2>/dev/null)" "7.5.0"
expect_match "mystery-tool:7.5 is based on 7.4 (TOOL_HOME present)" "$($E image inspect mystery-tool:7.5 --format '{{json .Config.Env}}' 2>/dev/null)" 'TOOL_HOME=/opt/tool'
check  "mystery-tool-7.5.tar exists"                       test -s "$QDATA/mystery-tool-7.5.tar"
expect_match "archive contains mystery-tool:7.5"           "$(tar -xOf "$QDATA/mystery-tool-7.5.tar" manifest.json index.json 2>/dev/null)" 'mystery-tool:7\.5'
summary
