#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
delete_ns nodeport-2
remove_qdata
cleanup_done
