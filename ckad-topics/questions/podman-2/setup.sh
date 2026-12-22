#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_cengine
make_qdata
mkdir -p "$QDATA/src"
cat > "$QDATA/src/app.sh" <<'EOF'
#!/bin/sh
echo "ckad-api running as uid $(id -u) in $APP_ENV"
EOF
$(cengine) rmi -f ckad-api:2.0.1 ckad-api:latest >/dev/null 2>&1 || true
info "Container engine: $(cengine)"
setup_done
