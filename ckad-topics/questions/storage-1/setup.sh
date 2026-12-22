#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
kubectl delete pv logs-pv --ignore-not-found >/dev/null 2>&1
ensure_ns storage-1
setup_done
