#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
delete_ns storage-2
delete_pvs_of_ns storage-2
kubectl delete sc ckad-local --ignore-not-found >/dev/null 2>&1
cleanup_done
