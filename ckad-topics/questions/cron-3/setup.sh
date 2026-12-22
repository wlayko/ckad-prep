#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns cron-3
kapply <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: db-backup
  namespace: cron-3
spec:
  schedule: "* * * * *"
  concurrencyPolicy: Allow
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: backup
            image: busybox:1.36
            command: ["sh", "-c", "echo backing up database; sleep 150"]
EOF
info "Waiting ~60s so that db-backup creates its first Job(s)…"
for i in $(seq 1 30); do
  [ -n "$(kubectl -n cron-3 get jobs -o name 2>/dev/null)" ] && break
  sleep 3
done
setup_done
