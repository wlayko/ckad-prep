#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
validate_begin
E=$(cengine); NEW=registry.ckad.local:5000/team-a/legacy-app:3.0; TAR="$QDATA/legacy-app-3.0.tar"
check  "image $NEW exists"                       $E image inspect $NEW
expect "new tag is the same image as legacy-app:latest" "$($E image inspect $NEW --format '{{.Id}}' 2>/dev/null)" "$($E image inspect legacy-app:latest --format '{{.Id}}' 2>/dev/null)"
expect "container legacy-test is running"         "$($E inspect legacy-test --format '{{.State.Running}}' 2>/dev/null)" "true"
expect_match "legacy-test runs the new tag"       "$($E inspect legacy-test --format '{{.Config.Image}}' 2>/dev/null)" 'registry\.ckad\.local:5000/team-a/legacy-app:3\.0'
expect_match "port 8080 published on host 18080"  "$($E port legacy-test 2>/dev/null)" '18080'
expect_match "http://localhost:18080 answers"     "$(curl -s -m 5 http://localhost:18080)" 'legacy-app v3'
expect_match "response.txt has the response"      "$(file_text "$QDATA/response.txt")" 'legacy-app v3'
check  "tarball exists"                           test -s "$TAR"
expect_match "tarball contains $NEW"              "$(tar -xOf "$TAR" manifest.json 2>/dev/null)" 'registry\.ckad\.local:5000/team-a/legacy-app:3\.0'
summary
