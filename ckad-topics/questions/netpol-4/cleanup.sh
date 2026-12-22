#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
delete_ns netpol-4 netpol-4-mon netpol-4-other
cleanup_done
