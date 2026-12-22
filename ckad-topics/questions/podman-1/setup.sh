#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
set -euo pipefail
setup_begin
ensure_cengine
make_qdata
mkdir -p "$QDATA/app"
cat > "$QDATA/app/Dockerfile" <<'EOF'
FROM docker.io/library/busybox:1.36
WORKDIR /app
COPY index.html /app/index.html
EXPOSE 8080
CMD ["httpd", "-f", "-p", "8080", "-h", "/app"]
EOF
echo '<h1>ckad-web 1.0</h1>' > "$QDATA/app/index.html"
$(cengine) rmi -f ckad-web:1.0 >/dev/null 2>&1 || true
info "Container engine: $(cengine)"
setup_done
