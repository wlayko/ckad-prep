#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns cron-5
make_qdata
kapply <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly-etl
  namespace: cron-5
spec:
  schedule: "0 3 * * *"
  jobTemplate:
    spec:
      backoffLimit: 1
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: etl
            image: busybox:1.36
            command: ["sh", "-c", "echo ETL-RUN-OK; echo rows=4211"]
EOF
setup_done
