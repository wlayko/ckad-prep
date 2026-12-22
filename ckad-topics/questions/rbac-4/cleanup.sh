#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
cleanup_begin
kubectl delete clusterrolebinding auditor-node-ns-reader auditor-view --ignore-not-found >/dev/null 2>&1
kubectl delete clusterrole node-namespace-reader --ignore-not-found >/dev/null 2>&1
delete_ns rbac-4 rbac-4-apps
cleanup_done
