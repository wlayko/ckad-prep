#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns netpol-4 netpol-4-mon netpol-4-other
kubectl label ns netpol-4-mon team=monitoring --overwrite >/dev/null
kubectl label ns netpol-4-other team=other --overwrite >/dev/null
web_pod netpol-4 metrics-api app=metrics-api 9090 "metrics ok"
kubectl -n netpol-4 expose pod metrics-api --name=metrics-svc --port=9090 >/dev/null
sleep_pod netpol-4-mon   prometheus app=prometheus
sleep_pod netpol-4-mon   grafana    app=grafana
sleep_pod netpol-4-other prometheus app=prometheus
wait_pod netpol-4 metrics-api; wait_pod netpol-4-mon prometheus; wait_pod netpol-4-mon grafana; wait_pod netpol-4-other prometheus
setup_done
