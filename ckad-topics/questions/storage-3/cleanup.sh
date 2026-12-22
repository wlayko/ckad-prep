#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
delete_ns storage-3
kubectl delete pv reports-pv --ignore-not-found >/dev/null 2>&1
cleanup_done
