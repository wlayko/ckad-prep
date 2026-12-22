#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
E=$(cengine)
if [ -n "$E" ]; then
  $E rm -f legacy-test >/dev/null 2>&1
  $E rmi -f registry.ckad.local:5000/team-a/legacy-app:3.0 legacy-app:latest >/dev/null 2>&1
fi
remove_qdata
cleanup_done
