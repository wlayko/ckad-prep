#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_ns storage-4
kapply <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata: {name: nginx-conf, namespace: storage-4}
data:
  default.conf: |
    server {
        listen 8080;
        location / {
            root  /usr/share/nginx/html;
            index index.html;
        }
    }
EOF
setup_done
