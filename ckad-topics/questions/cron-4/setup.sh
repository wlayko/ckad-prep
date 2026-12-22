#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns cron-4
make_qdata
cat > "$QDATA/cronjob.yaml" <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: metrics-push
  namespace: cron-4
spec:
  schedule: "*/10 * * *"
  backoffLimit: 3
  jobTemplate:
    successfulJobsHistoryLimit: 2
    spec:
      template:
        spec:
          completions: 3
          restartPolicy: Always
          containers:
          - name: pusher
            image: busybox:1.36
            command: ["sh", "-c", "echo pushing metrics"]
EOF
setup_done
