#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
E=$(cengine)
[ -n "$E" ] && $E rmi -f ckad-api:2.0.1 ckad-api:latest >/dev/null 2>&1
remove_qdata
cleanup_done
