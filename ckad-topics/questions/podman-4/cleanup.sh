#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
E=$(cengine)
[ -n "$E" ] && $E rmi -f mystery-tool:7.5 mystery-tool:7.4 >/dev/null 2>&1
remove_qdata
cleanup_done
