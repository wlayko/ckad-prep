#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
E=$(cengine)
[ -n "$E" ] && $E rmi -f ckad-web:1.0 >/dev/null 2>&1
remove_qdata
cleanup_done
