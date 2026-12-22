#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
delete_ns ingress-1
cleanup_done
